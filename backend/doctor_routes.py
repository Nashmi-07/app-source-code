from datetime import date, timedelta
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from patient_routes import now_local, slot_datetime, MessageInput, RejectBookingInput, can_reject_booking, reject_booking


class BookingSnapshot(BaseModel):
    booking_date: date
    booking_time: str = Field(pattern=r'^\d{2}:\d{2}$')
    visit_address: str = Field(max_length=255)


class ReportInput(BaseModel):
    diagnosis: str = Field(min_length=1, max_length=4000)
    treatment: str = Field(min_length=1, max_length=4000)
    recommendations: str = Field(default='', max_length=4000)


SELECT = '''SELECT b.booking_id, b.patient_id, b.status, b.visit_address,
    b.confirmation_requested, DATE_FORMAT(b.booking_date, '%Y-%m-%d') AS booking_date,
    TIME_FORMAT(b.booking_time, '%H:%i') AS booking_time,
    CONCAT_WS(' ', p.first_name, p.last_name) AS patient_name,
    CASE WHEN b.status NOT IN ('Cancelled', 'Rejected') THEN p.phone_number END AS phone_number,
    CASE WHEN b.status NOT IN ('Cancelled', 'Rejected') THEN p.medical_status END AS medical_status,
    CASE WHEN b.status NOT IN ('Cancelled', 'Rejected') THEN p.gender END AS gender,
    CASE WHEN b.status NOT IN ('Cancelled', 'Rejected') THEN DATE_FORMAT(p.date_of_birth, '%Y-%m-%d') END AS date_of_birth
    FROM bookings b JOIN patient p ON p.patient_id=b.patient_id'''


def install_doctor_routes(app, db_cursor, get_current_session, profile_completed):
    router = APIRouter(prefix='/doctor', tags=['Doctor services'])

    def doctor_id(session):
        if session['role'] != 'doctor':
            raise HTTPException(403, 'Doctor account required')
        return session['account_id']

    def check_doctor(c, did, lock=False):
        c.execute('SELECT * FROM doctor WHERE doctor_id=%s' + (' FOR UPDATE' if lock else ''), (did,))
        row = c.fetchone()
        if not row:
            raise HTTPException(401, 'Account not found')
        if not profile_completed(row, 'doctor'):
            raise HTTPException(403, 'Complete profile first')

    def own_booking(c, did, bid, lock=False):
        c.execute('''SELECT booking_id, patient_id, status, visit_address, confirmation_requested,
            DATE_FORMAT(booking_date, '%Y-%m-%d') AS booking_date,
            TIME_FORMAT(booking_time, '%H:%i') AS booking_time FROM bookings
            WHERE booking_id=%s AND doctor_id=%s''' + (' FOR UPDATE' if lock else ''), (bid, did))
        row = c.fetchone()
        if not row:
            raise HTTPException(404, 'Booking not found')
        return row

    def start(b):
        return slot_datetime(date.fromisoformat(b['booking_date']), b['booking_time'])

    def same_snapshot(b, data):
        if (b['booking_date'] != data.booking_date.isoformat() or
                b['booking_time'] != data.booking_time or b['visit_address'] != data.visit_address):
            raise HTTPException(409, 'Booking changed; refresh first')

    @router.get('/bookings')
    def bookings(session=Depends(get_current_session)):
        did = doctor_id(session)
        with db_cursor() as c:
            check_doctor(c, did)
            c.execute(SELECT + ' WHERE b.doctor_id=%s ORDER BY b.booking_date, b.booking_time, b.booking_id', (did,))
            rows = c.fetchall()
        now = now_local()
        for b in rows:
            b['confirmation_requested'] = bool(b['confirmation_requested'])
            b['upcoming'] = b['status'] in ('Pending', 'Confirmed') and start(b) > now
            b['can_reject'] = can_reject_booking(b)
            b['can_request'] = b['status'] == 'Pending' and not b['confirmation_requested'] and start(b) > now
            b['can_complete'] = b['status'] == 'Confirmed' and start(b) + timedelta(hours=1) <= now
        return {'bookings': rows}

    @router.post('/bookings/{booking_id}/reject')
    def reject(booking_id: int, data: RejectBookingInput, session=Depends(get_current_session)):
        did = doctor_id(session)
        with db_cursor() as c:
            check_doctor(c, did, True)
            return reject_booking(c, booking_id, data, doctor_id=did)

    @router.post('/bookings/{booking_id}/request-confirmation')
    def request_confirmation(booking_id: int, data: BookingSnapshot, session=Depends(get_current_session)):
        did = doctor_id(session)
        with db_cursor() as c:
            check_doctor(c, did, True)
            b = own_booking(c, did, booking_id, True)
            same_snapshot(b, data)
            if b['status'] != 'Pending' or start(b) <= now_local():
                raise HTTPException(409, 'Booking cannot be confirmed')
            c.execute('UPDATE bookings SET confirmation_requested=1 WHERE booking_id=%s AND doctor_id=%s', (booking_id, did))
        return {'booking_id': booking_id, 'confirmation_requested': True}

    @router.post('/bookings/{booking_id}/complete')
    def complete(booking_id: int, data: BookingSnapshot, session=Depends(get_current_session)):
        did = doctor_id(session)
        with db_cursor() as c:
            check_doctor(c, did, True)
            b = own_booking(c, did, booking_id, True)
            same_snapshot(b, data)
            if b['status'] != 'Confirmed' or start(b) + timedelta(hours=1) > now_local():
                raise HTTPException(409, 'Only finished confirmed visits can be completed')
            c.execute("UPDATE bookings SET status='Completed' WHERE booking_id=%s AND doctor_id=%s", (booking_id, did))
        return {'booking_id': booking_id, 'status': 'Completed'}

    @router.get('/reports')
    def reports(session=Depends(get_current_session)):
        did = doctor_id(session)
        with db_cursor() as c:
            check_doctor(c, did)
            c.execute('''SELECT r.report_id, CONCAT_WS(' ',p.first_name,p.last_name) AS patient_name,
                r.diagnosis,r.treatment,r.recommendations,DATE_FORMAT(r.report_date,'%Y-%m-%d') AS report_date
                FROM medical_reports r JOIN patient p ON p.patient_id=r.patient_id
                WHERE r.doctor_id=%s ORDER BY r.report_date DESC,r.report_id DESC''', (did,))
            return {'reports': c.fetchall()}

    @router.post('/bookings/{booking_id}/reports', status_code=201)
    def create_report(booking_id: int, data: ReportInput, session=Depends(get_current_session)):
        did = doctor_id(session)
        if not data.diagnosis.strip() or not data.treatment.strip():
            raise HTTPException(422, 'Diagnosis and treatment required')
        with db_cursor() as c:
            check_doctor(c, did, True)
            b = own_booking(c, did, booking_id, True)
            if b['status'] != 'Completed':
                raise HTTPException(409, 'Complete the appointment first')
            c.execute('''INSERT INTO medical_reports(patient_id,doctor_id,diagnosis,treatment,recommendations)
                VALUES (%s,%s,%s,%s,%s)''', (b['patient_id'], did, data.diagnosis.strip(), data.treatment.strip(), data.recommendations.strip()))
            rid = c.lastrowid
        return {'report_id': rid}

    @router.get('/bookings/{booking_id}/messages')
    def messages(booking_id: int, session=Depends(get_current_session)):
        did = doctor_id(session)
        with db_cursor() as c:
            check_doctor(c, did)
            b = own_booking(c, did, booking_id)
            if b['status'] not in ('Confirmed', 'Completed'):
                raise HTTPException(403, 'Chat not available')
            c.execute('''SELECT message_id,sender_type,message,DATE_FORMAT(sent_at,'%Y-%m-%d %H:%i') AS sent_at
                FROM chat_messages WHERE booking_id=%s ORDER BY message_id''', (booking_id,))
            return {'messages': c.fetchall(), 'can_send': b['status'] == 'Confirmed'}

    @router.post('/bookings/{booking_id}/messages', status_code=201)
    def send(booking_id: int, data: MessageInput, session=Depends(get_current_session)):
        did = doctor_id(session)
        if not data.message.strip():
            raise HTTPException(422, 'Message required')
        with db_cursor() as c:
            check_doctor(c, did, True)
            b = own_booking(c, did, booking_id, True)
            if b['status'] != 'Confirmed':
                raise HTTPException(403, 'Chat not available')
            c.execute("INSERT INTO chat_messages(booking_id,sender_type,message) VALUES (%s,'Doctor',%s)", (booking_id,data.message.strip()))
            mid = c.lastrowid
        return {'message_id': mid}

    app.include_router(router)
