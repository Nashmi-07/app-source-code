from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field, ConfigDict
from typing import Literal
from argon2 import PasswordHasher
from argon2.exceptions import VerificationError, InvalidHashError
from datetime import date
from patient_routes import RejectBookingInput, can_reject_booking, reject_booking
from mysql.connector import IntegrityError


class DoctorDetails(BaseModel):
    full_name: str = Field(min_length=1, max_length=100)
    phone_number: str = Field(pattern=r'^(07[0-9]{8}|\+9627[0-9]{8})$')
    specialization: str = Field(min_length=1, max_length=100)


class DoctorCreate(DoctorDetails):
    national_id: str = Field(pattern=r'^[0-9]{10}$')
    password: str = Field(min_length=8, max_length=128)


class PatientCreate(BaseModel):
    model_config = ConfigDict(extra='forbid')
    national_id: str = Field(pattern=r'^[0-9]{10}$')
    password: str = Field(min_length=8, max_length=128)
    first_name: str = Field(min_length=1, max_length=50)
    last_name: str = Field(min_length=1, max_length=50)
    phone_number: str = Field(pattern=r'^(07[0-9]{8}|\+9627[0-9]{8})$')
    date_of_birth: date
    gender: Literal['Male', 'Female']


class AdminDelete(BaseModel):
    model_config = ConfigDict(extra='forbid')
    current_password: str = Field(min_length=1, max_length=128)
    confirm: Literal[True]
    delete_linked_records: bool = False


class ReviewInput(BaseModel):
    status: Literal['Reviewed', 'Flagged']
    notes: str = Field(default='', max_length=2000)


BOOKINGS = '''SELECT b.booking_id,b.patient_id,b.doctor_id,b.status,
    DATE_FORMAT(b.booking_date,'%Y-%m-%d') AS booking_date,
    TIME_FORMAT(b.booking_time,'%H:%i') AS booking_time,
    b.visit_address,b.confirmation_requested,
    CONCAT_WS(' ',p.first_name,p.last_name) AS patient_name,
    d.full_name AS doctor_name
    FROM bookings b JOIN patient p ON p.patient_id=b.patient_id
    JOIN doctor d ON d.doctor_id=b.doctor_id'''


def install_admin_routes(app, db_cursor, get_current_session, profile_completed):
    router = APIRouter(prefix='/admin', tags=['Admin services'])
    hasher = PasswordHasher()

    def require_admin(session=Depends(get_current_session)):
        if session['role'] != 'admin':
            raise HTTPException(403, 'Admin account required')
        aid = session['account_id']
        with db_cursor() as c:
            c.execute('SELECT admin_id, phone_number FROM admin WHERE admin_id=%s', (aid,))
            account = c.fetchone()
        if not account:
            raise HTTPException(401, 'Account not found')
        if not profile_completed(account, 'admin'):
            raise HTTPException(403, 'Complete profile first')
        return aid

    def doctor_values(data):
        name, spec = data.full_name.strip(), data.specialization.strip()
        if not name or not spec:
            raise HTTPException(422, 'Name and specialization required')
        phone = data.phone_number
        if phone.startswith('07'):
            phone = '+962' + phone[1:]
        return name, phone, spec

    @router.get('/summary')
    def summary(aid=Depends(require_admin)):
        with db_cursor() as c:
            c.execute('''SELECT (SELECT COUNT(*) FROM doctor) AS doctors,
                (SELECT COUNT(*) FROM patient) AS patients,
                (SELECT COUNT(*) FROM bookings WHERE status='Pending') AS pending,
                (SELECT COUNT(*) FROM bookings WHERE status='Confirmed') AS confirmed''')
            return c.fetchone()

    @router.get('/doctors')
    def doctors(aid=Depends(require_admin)):
        with db_cursor() as c:
            c.execute('SELECT doctor_id,national_id,full_name,phone_number,specialization FROM doctor ORDER BY full_name,doctor_id')
            return {'doctors': c.fetchall()}

    @router.post('/doctors', status_code=201)
    def create_doctor(data: DoctorCreate, aid=Depends(require_admin)):
        name, phone, spec = doctor_values(data)
        hashed = hasher.hash(data.password)
        with db_cursor() as c:
            try:
                c.execute('''INSERT INTO doctor(national_id,full_name,password_hash,phone_number,specialization)
                    VALUES (%s,%s,%s,%s,%s)''', (data.national_id,name,hashed,phone,spec))
            except IntegrityError as e:
                if e.errno == 1062:
                    raise HTTPException(409, 'National ID already registered') from e
                raise
            return {'doctor_id': c.lastrowid}

    @router.patch('/doctors/{doctor_id}')
    def update_doctor(doctor_id: int, data: DoctorDetails, aid=Depends(require_admin)):
        name, phone, spec = doctor_values(data)
        with db_cursor() as c:
            c.execute('SELECT doctor_id FROM doctor WHERE doctor_id=%s FOR UPDATE', (doctor_id,))
            if not c.fetchone():
                raise HTTPException(404, 'Doctor not found')
            c.execute('UPDATE doctor SET full_name=%s,phone_number=%s,specialization=%s WHERE doctor_id=%s', (name,phone,spec,doctor_id))
        return {'doctor_id': doctor_id}

    @router.get('/patients')
    def patients(aid=Depends(require_admin)):
        with db_cursor() as c:
            c.execute('''SELECT patient_id,national_id,first_name,last_name,phone_number
                FROM patient ORDER BY first_name,last_name,patient_id''')
            return {'patients': c.fetchall()}

    @router.post('/patients', status_code=201)
    def create_patient(data: PatientCreate, aid=Depends(require_admin)):
        first, last = data.first_name.strip(), data.last_name.strip()
        if not first or not last:
            raise HTTPException(422, 'First and last names required')
        if not date(1900, 1, 1) <= data.date_of_birth <= date.today():
            raise HTTPException(422, 'Invalid date of birth')
        phone = data.phone_number
        if phone.startswith('07'):
            phone = '+962' + phone[1:]
        hashed = hasher.hash(data.password)
        with db_cursor() as c:
            try:
                c.execute('''INSERT INTO patient(national_id,first_name,last_name,password_hash,
                    phone_number,date_of_birth,gender) VALUES (%s,%s,%s,%s,%s,%s,%s)''',
                    (data.national_id,first,last,hashed,phone,data.date_of_birth,data.gender))
            except IntegrityError as e:
                if e.errno == 1062:
                    raise HTTPException(409, 'National ID already registered') from e
                raise
            return {'patient_id': c.lastrowid}

    def delete_user(role, account_id, data, aid, session):
        # Only these fixed identifiers may be interpolated into SQL.
        table, key = {'patient': ('patient', 'patient_id'),
                      'doctor': ('doctor', 'doctor_id')}[role]
        if data.confirm is not True or account_id <= 0:
            raise HTTPException(422, 'Valid account and confirmation required')
        with db_cursor() as c:
            c.execute('SELECT password_hash FROM admin WHERE admin_id=%s FOR UPDATE', (aid,))
            admin = c.fetchone()
            if not admin:
                raise HTTPException(401, 'Admin account not found')
            c.execute('SELECT token_hash FROM sessions WHERE token_hash=%s AND account_id=%s AND role=%s AND expires_at > UTC_TIMESTAMP() FOR UPDATE',
                      (session['token_hash'], aid, 'admin'))
            if not c.fetchone():
                raise HTTPException(401, 'Invalid or expired session')
            try:
                hasher.verify(admin['password_hash'], data.current_password)
            except (VerificationError, InvalidHashError):
                raise HTTPException(403, 'Current admin password is incorrect')
            c.execute(f'SELECT {key} FROM {table} WHERE {key}=%s FOR UPDATE', (account_id,))
            if not c.fetchone():
                raise HTTPException(404, 'Account not found')
            c.execute(f'SELECT booking_id FROM bookings WHERE {key}=%s FOR UPDATE', (account_id,))
            bookings = c.fetchall()
            c.execute(f'SELECT report_id FROM medical_reports WHERE {key}=%s FOR UPDATE', (account_id,))
            reports = c.fetchall()
            if (bookings or reports) and not data.delete_linked_records:
                raise HTTPException(409, 'Account has linked appointments or reports; separate confirmation required')
            if bookings:
                c.execute(f'DELETE m FROM chat_messages m JOIN bookings b ON b.booking_id=m.booking_id WHERE b.{key}=%s', (account_id,))
                c.execute(f'DELETE m FROM admin_monitoring m JOIN bookings b ON b.booking_id=m.booking_id WHERE b.{key}=%s', (account_id,))
            if reports:
                c.execute(f'DELETE FROM medical_reports WHERE {key}=%s', (account_id,))
            if bookings:
                c.execute(f'DELETE FROM bookings WHERE {key}=%s', (account_id,))
            c.execute('DELETE FROM sessions WHERE account_id=%s AND role=%s', (account_id,role))
            c.execute(f'DELETE FROM {table} WHERE {key}=%s', (account_id,))
        return {'deleted': True, 'bookings_deleted': len(bookings), 'reports_deleted': len(reports)}

    @router.post('/patients/{patient_id}/delete')
    def delete_patient(patient_id: int, data: AdminDelete, aid=Depends(require_admin), session=Depends(get_current_session)):
        return delete_user('patient', patient_id, data, aid, session)

    @router.post('/doctors/{doctor_id}/delete')
    def delete_doctor(doctor_id: int, data: AdminDelete, aid=Depends(require_admin), session=Depends(get_current_session)):
        return delete_user('doctor', doctor_id, data, aid, session)

    @router.get('/bookings')
    def bookings(aid=Depends(require_admin)):
        with db_cursor() as c:
            c.execute(BOOKINGS + ' ORDER BY b.booking_date DESC,b.booking_time DESC,b.booking_id DESC')
            rows = c.fetchall()
        for row in rows:
            row['can_reject'] = can_reject_booking(row)
        return {'bookings': rows}

    @router.post('/bookings/{booking_id}/reject')
    def reject(booking_id: int, data: RejectBookingInput, aid=Depends(require_admin)):
        with db_cursor() as c:
            return reject_booking(c, booking_id, data)

    @router.get('/conversations')
    def conversations(aid=Depends(require_admin)):
        with db_cursor() as c:
            c.execute(BOOKINGS + ''' WHERE EXISTS (SELECT 1 FROM chat_messages m WHERE m.booking_id=b.booking_id)
                ORDER BY b.booking_date DESC,b.booking_time DESC,b.booking_id DESC''')
            return {'conversations': c.fetchall()}

    @router.get('/conversations/{booking_id}')
    def conversation(booking_id: int, aid=Depends(require_admin)):
        with db_cursor() as c:
            c.execute('SELECT booking_id FROM bookings WHERE booking_id=%s', (booking_id,))
            if not c.fetchone():
                raise HTTPException(404, 'Booking not found')
            c.execute('''SELECT message_id,sender_type,message,DATE_FORMAT(sent_at,'%Y-%m-%d %H:%i') AS sent_at
                FROM chat_messages WHERE booking_id=%s ORDER BY message_id''', (booking_id,))
            messages = c.fetchall()
            # Record each inspection, including read-only access.
            c.execute('''INSERT INTO admin_monitoring(admin_id,booking_id,status,notes)
                VALUES (%s,%s,'Reviewed',%s)''', (aid,booking_id,'Conversation opened'))
            c.execute('''SELECT m.status,m.notes,DATE_FORMAT(m.reviewed_at,'%Y-%m-%d %H:%i') AS reviewed_at,
                a.full_name AS admin_name FROM admin_monitoring m JOIN admin a ON a.admin_id=m.admin_id
                WHERE m.booking_id=%s ORDER BY m.monitoring_id DESC LIMIT 50''', (booking_id,))
            return {'messages': messages, 'reviews': c.fetchall()}

    @router.post('/conversations/{booking_id}/reviews', status_code=201)
    def review(booking_id: int, data: ReviewInput, aid=Depends(require_admin)):
        if data.status == 'Flagged' and not data.notes.strip():
            raise HTTPException(422, 'Flag reason required')
        with db_cursor() as c:
            c.execute('SELECT booking_id FROM bookings WHERE booking_id=%s', (booking_id,))
            if not c.fetchone():
                raise HTTPException(404, 'Booking not found')
            c.execute('INSERT INTO admin_monitoring(admin_id,booking_id,status,notes) VALUES (%s,%s,%s,%s)', (aid,booking_id,data.status,data.notes.strip()))
            return {'monitoring_id': c.lastrowid}

    app.include_router(router)
