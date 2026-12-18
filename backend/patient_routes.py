from datetime import date, datetime, time, timedelta
from zoneinfo import ZoneInfo
from typing import Literal
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field

AMMAN = ZoneInfo('Asia/Amman')
SLOTS = ('09:00', '11:00', '13:00', '15:00')


def now_local():
    return datetime.now(AMMAN)


def slot_datetime(day, slot):
    return datetime.combine(day, time.fromisoformat(slot), tzinfo=AMMAN)


def allowed_slot(day, slot, now):
    return (slot in SLOTS and day <= now.date() + timedelta(days=365)
            and slot_datetime(day, slot) >= now + timedelta(hours=12))


class BookingInput(BaseModel):
    doctor_id: int = Field(gt=0)
    booking_date: date
    booking_time: str = Field(pattern=r'^\d{2}:\d{2}$')
    visit_address: str = Field(min_length=1, max_length=255)


class MessageInput(BaseModel):
    message: str = Field(min_length=1, max_length=2000)


class RejectBookingInput(BaseModel):
    booking_date: date
    booking_time: str = Field(pattern=r'^\d{2}:\d{2}$')
    visit_address: str = Field(max_length=255)
    status: Literal['Pending', 'Confirmed']


def can_reject_booking(row):
    return (row['status'] in ('Pending', 'Confirmed') and
            slot_datetime(date.fromisoformat(row['booking_date']), row['booking_time']) > now_local())


def reject_booking(c, booking_id, data, doctor_id=None):
    # Lock the doctor before the booking, consistent with booking writes.
    if doctor_id is None:
        c.execute('SELECT doctor_id FROM bookings WHERE booking_id=%s', (booking_id,))
        row = c.fetchone()
        if not row:
            raise HTTPException(404, 'Booking not found')
        doctor_id = row['doctor_id']
    c.execute('SELECT doctor_id FROM doctor WHERE doctor_id=%s FOR UPDATE', (doctor_id,))
    if not c.fetchone():
        raise HTTPException(404, 'Doctor not found')
    c.execute("""SELECT status, visit_address,
        DATE_FORMAT(booking_date, '%Y-%m-%d') AS booking_date,
        TIME_FORMAT(booking_time, '%H:%i') AS booking_time
        FROM bookings WHERE booking_id=%s AND doctor_id=%s FOR UPDATE""", (booking_id, doctor_id))
    row = c.fetchone()
    if not row:
        raise HTTPException(404, 'Booking not found')
    if (row['status'] != data.status or row['booking_date'] != data.booking_date.isoformat()
            or row['booking_time'] != data.booking_time or row['visit_address'] != data.visit_address):
        raise HTTPException(409, 'Booking changed; refresh first')
    if not can_reject_booking(row):
        raise HTTPException(409, 'Booking cannot be rejected')
    c.execute("UPDATE bookings SET status='Rejected', confirmation_requested=0 WHERE booking_id=%s AND doctor_id=%s", (booking_id, doctor_id))
    return {'booking_id': booking_id, 'status': 'Rejected'}


BOOKING_SELECT = '''SELECT b.booking_id, b.doctor_id, d.full_name AS doctor_name,
    DATE_FORMAT(b.booking_date, '%Y-%m-%d') AS booking_date,
    TIME_FORMAT(b.booking_time, '%H:%i') AS booking_time,
    b.visit_address, b.status, b.confirmation_requested
    FROM bookings b JOIN doctor d ON d.doctor_id = b.doctor_id'''


def install_patient_routes(app, db_cursor, get_current_session, profile_completed):
    router = APIRouter(prefix='/patient', tags=['Patient services'])

    def patient_id(session):
        if session['role'] != 'patient':
            raise HTTPException(403, 'Patient account required')
        return session['account_id']

    def check_patient(cursor, pid, lock=False):
        cursor.execute('SELECT * FROM patient WHERE patient_id = %s' +
                       (' FOR UPDATE' if lock else ''), (pid,))
        row = cursor.fetchone()
        if not row:
            raise HTTPException(401, 'Account not found')
        if not profile_completed(row, 'patient'):
            raise HTTPException(403, 'Complete profile first')

    def check_doctor(cursor, did, lock=False):
        cursor.execute('SELECT doctor_id FROM doctor WHERE doctor_id = %s' +
                       (' FOR UPDATE' if lock else ''), (did,))
        if not cursor.fetchone():
            raise HTTPException(404, 'Doctor not found')

    def own_booking(cursor, pid, bid, lock=False):
        cursor.execute('SELECT * FROM bookings WHERE booking_id = %s AND patient_id = %s' +
                       (' FOR UPDATE' if lock else ''), (bid, pid))
        row = cursor.fetchone()
        if not row:
            raise HTTPException(404, 'Booking not found')
        return row

    def active_future(row):
        # MySQL TIME may be a timedelta.
        t = row['booking_time']
        if isinstance(t, timedelta):
            start = datetime.combine(row['booking_date'], time(), tzinfo=AMMAN) + t
        else:
            start = datetime.combine(row['booking_date'], t, tzinfo=AMMAN)
        return row['status'] in ('Pending', 'Confirmed') and start > now_local()

    def occupied(cursor, pid, did, day, exclude=0, lock=False):
        cursor.execute('''SELECT TIME_FORMAT(booking_time, '%H:%i') AS slot
            FROM bookings WHERE booking_date = %s AND booking_id <> %s
            AND status NOT IN ('Cancelled', 'Rejected') AND (doctor_id = %s OR patient_id = %s)'''
            + (' FOR UPDATE' if lock else ''), (day, exclude, did, pid))
        return {r['slot'] for r in cursor.fetchall()}

    def validate_booking(data):
        if not data.visit_address.strip():
            raise HTTPException(422, 'Address required')
        if not allowed_slot(data.booking_date, data.booking_time, now_local()):
            raise HTTPException(422, 'Booking must use a valid slot at least 12 hours ahead')

    @router.get('/doctors')
    def doctors(session=Depends(get_current_session)):
        pid = patient_id(session)
        with db_cursor() as c:
            check_patient(c, pid)
            c.execute('SELECT doctor_id, full_name, specialization FROM doctor ORDER BY full_name, doctor_id')
            return {'doctors': c.fetchall()}

    @router.get('/availability')
    def availability(doctor_id: int, booking_date: date, exclude_booking_id: int = 0,
                     session=Depends(get_current_session)):
        pid = patient_id(session)
        now = now_local()
        with db_cursor() as c:
            check_patient(c, pid)
            check_doctor(c, doctor_id)
            if exclude_booking_id:
                old = own_booking(c, pid, exclude_booking_id)
                if old['doctor_id'] != doctor_id or not active_future(old):
                    raise HTTPException(409, 'Booking cannot be rescheduled')
            taken = occupied(c, pid, doctor_id, booking_date, exclude_booking_id)
        return {'slots': [s for s in SLOTS if s not in taken and allowed_slot(booking_date, s, now)]}

    @router.get('/bookings')
    def bookings(session=Depends(get_current_session)):
        pid = patient_id(session)
        now = now_local()
        with db_cursor() as c:
            check_patient(c, pid)
            c.execute(BOOKING_SELECT + ' WHERE b.patient_id = %s ORDER BY b.booking_date, b.booking_time, b.booking_id', (pid,))
            rows = c.fetchall()
        for r in rows:
            r['confirmation_requested'] = bool(r['confirmation_requested'])
            r['upcoming'] = (r['status'] in ('Pending', 'Confirmed') and
                slot_datetime(date.fromisoformat(r['booking_date']), r['booking_time']) > now)
        return {'bookings': rows}

    @router.post('/bookings', status_code=201)
    def create(data: BookingInput, session=Depends(get_current_session)):
        pid = patient_id(session)
        with db_cursor() as c:
            # Serialize writes by patient and doctor; future staff routes must use same locks.
            check_patient(c, pid, lock=True)
            check_doctor(c, data.doctor_id, lock=True)
            validate_booking(data)
            if data.booking_time in occupied(c, pid, data.doctor_id, data.booking_date, lock=True):
                raise HTTPException(409, 'Slot no longer available')
            c.execute('''INSERT INTO bookings (patient_id, doctor_id, booking_date, booking_time, visit_address, status)
                VALUES (%s, %s, %s, %s, %s, 'Pending')''',
                (pid, data.doctor_id, data.booking_date, data.booking_time, data.visit_address.strip()))
            bid = c.lastrowid
        return {'booking_id': bid, 'status': 'Pending'}

    @router.patch('/bookings/{booking_id}')
    def reschedule(booking_id: int, data: BookingInput, session=Depends(get_current_session)):
        pid = patient_id(session)
        with db_cursor() as c:
            check_patient(c, pid, lock=True)
            # Read the assigned doctor, then lock doctor before locking bookings.
            old = own_booking(c, pid, booking_id)
            if old['doctor_id'] != data.doctor_id:
                raise HTTPException(422, 'Rescheduling must keep the same doctor')
            check_doctor(c, data.doctor_id, lock=True)
            old = own_booking(c, pid, booking_id, lock=True)
            if not active_future(old):
                raise HTTPException(409, 'Booking cannot be rescheduled')
            validate_booking(data)
            if data.booking_time in occupied(c, pid, data.doctor_id, data.booking_date, booking_id, lock=True):
                raise HTTPException(409, 'Slot no longer available')
            c.execute('''UPDATE bookings SET booking_date=%s, booking_time=%s, visit_address=%s, status='Pending', confirmation_requested=0
                WHERE booking_id=%s AND patient_id=%s''',
                (data.booking_date, data.booking_time, data.visit_address.strip(), booking_id, pid))
        return {'booking_id': booking_id, 'status': 'Pending'}

    @router.post('/bookings/{booking_id}/cancel')
    def cancel(booking_id: int, session=Depends(get_current_session)):
        pid = patient_id(session)
        with db_cursor() as c:
            check_patient(c, pid, lock=True)
            old = own_booking(c, pid, booking_id)
            check_doctor(c, old['doctor_id'], lock=True)
            old = own_booking(c, pid, booking_id, lock=True)
            if not active_future(old):
                raise HTTPException(409, 'Booking cannot be cancelled')
            c.execute("UPDATE bookings SET status='Cancelled', confirmation_requested=0 WHERE booking_id=%s AND patient_id=%s", (booking_id, pid))
        return {'booking_id': booking_id, 'status': 'Cancelled'}

    @router.post('/bookings/{booking_id}/confirm')
    def confirm(booking_id: int, data: BookingInput, session=Depends(get_current_session)):
        pid = patient_id(session)
        with db_cursor() as c:
            check_patient(c, pid, lock=True)
            old = own_booking(c, pid, booking_id)
            check_doctor(c, old['doctor_id'], lock=True)
            old = own_booking(c, pid, booking_id, lock=True)
            t = old['booking_time']
            if isinstance(t, timedelta):
                t = (datetime.combine(old['booking_date'], time()) + t).strftime('%H:%M')
            else:
                t = t.strftime('%H:%M')
            if (old['doctor_id'] != data.doctor_id or old['booking_date'] != data.booking_date
                    or t != data.booking_time or old['visit_address'] != data.visit_address):
                raise HTTPException(409, 'Booking changed; refresh first')
            if old['status'] != 'Pending' or not old['confirmation_requested'] or not active_future(old):
                raise HTTPException(409, 'Confirmation not requested or booking expired')
            c.execute("UPDATE bookings SET status='Confirmed', confirmation_requested=0 WHERE booking_id=%s AND patient_id=%s", (booking_id, pid))
        return {'booking_id': booking_id, 'status': 'Confirmed'}

    @router.get('/reports')
    def reports(session=Depends(get_current_session)):
        pid = patient_id(session)
        with db_cursor() as c:
            check_patient(c, pid)
            c.execute('''SELECT r.report_id, d.full_name AS doctor_name, r.diagnosis, r.treatment,
                r.recommendations, DATE_FORMAT(r.report_date, '%Y-%m-%d') AS report_date
                FROM medical_reports r JOIN doctor d ON d.doctor_id=r.doctor_id
                WHERE r.patient_id=%s ORDER BY r.report_date DESC, r.report_id DESC''', (pid,))
            return {'reports': c.fetchall()}

    @router.get('/bookings/{booking_id}/messages')
    def messages(booking_id: int, session=Depends(get_current_session)):
        pid = patient_id(session)
        with db_cursor() as c:
            check_patient(c, pid)
            b = own_booking(c, pid, booking_id)
            if b['status'] not in ('Confirmed', 'Completed'):
                raise HTTPException(403, 'Chat not available')
            c.execute('''SELECT message_id, sender_type, message,
                DATE_FORMAT(sent_at, '%Y-%m-%d %H:%i') AS sent_at FROM chat_messages
                WHERE booking_id=%s ORDER BY message_id''', (booking_id,))
            return {'messages': c.fetchall(), 'can_send': b['status'] == 'Confirmed'}

    @router.post('/bookings/{booking_id}/messages', status_code=201)
    def send(booking_id: int, data: MessageInput, session=Depends(get_current_session)):
        pid = patient_id(session)
        if not data.message.strip():
            raise HTTPException(422, 'Message required')
        with db_cursor() as c:
            check_patient(c, pid, lock=True)
            b = own_booking(c, pid, booking_id, lock=True)
            if b['status'] != 'Confirmed':
                raise HTTPException(403, 'Chat not available')
            c.execute("INSERT INTO chat_messages (booking_id, sender_type, message) VALUES (%s, 'Patient', %s)",
                      (booking_id, data.message.strip()))
            mid = c.lastrowid
        return {'message_id': mid}

    app.include_router(router)
