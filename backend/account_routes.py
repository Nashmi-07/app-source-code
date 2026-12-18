from datetime import date
from typing import Literal

from argon2 import PasswordHasher
from argon2.exceptions import VerificationError, InvalidHashError
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field, ConfigDict


class AccountUpdate(BaseModel):
    model_config = ConfigDict(extra='forbid')
    phone_number: str = Field(pattern=r'^(07[0-9]{8}|\+9627[0-9]{8})$')
    first_name: str | None = Field(default=None, max_length=50)
    last_name: str | None = Field(default=None, max_length=50)
    full_name: str | None = Field(default=None, max_length=100)
    specialization: str | None = Field(default=None, max_length=100)
    date_of_birth: date | None = None
    gender: Literal['Male', 'Female'] | None = None
    medical_status: str | None = Field(default=None, max_length=2000)
    current_password: str | None = Field(default=None, max_length=128)
    new_password: str | None = Field(default=None, min_length=8, max_length=128)


class AccountDelete(BaseModel):
    model_config = ConfigDict(extra='forbid')
    current_password: str = Field(min_length=1, max_length=128)
    confirm: Literal[True]


def install_account_routes(app, db_cursor, get_current_session, profile_completed):
    router = APIRouter(tags=['My account'])
    hasher = PasswordHasher()
    tables = {'patient': ('patient', 'patient_id'),
              'doctor': ('doctor', 'doctor_id'),
              'admin': ('admin', 'admin_id')}

    @router.patch('/users/me/account')
    def update_account(data: AccountUpdate, session=Depends(get_current_session)):
        role = session['role']
        if role not in tables:
            raise HTTPException(403, 'Unknown account role')
        table, key = tables[role]
        aid = session['account_id']
        phone = data.phone_number
        if phone.startswith('07'):
            phone = '+962' + phone[1:]
        changes = {'phone_number': phone}
        if role == 'patient':
            first, last = (data.first_name or '').strip(), (data.last_name or '').strip()
            if not first or not last or not data.date_of_birth or not data.gender:
                raise HTTPException(422, 'Complete all required fields')
            if not date(1900, 1, 1) <= data.date_of_birth <= date.today():
                raise HTTPException(422, 'Invalid date of birth')
            changes.update(first_name=first, last_name=last, date_of_birth=data.date_of_birth,
                           gender=data.gender, medical_status=data.medical_status)
        else:
            name = (data.full_name or '').strip()
            if not name:
                raise HTTPException(422, 'Full name required')
            changes['full_name'] = name
            if role == 'doctor':
                spec = (data.specialization or '').strip()
                if not spec:
                    raise HTTPException(422, 'Specialization required')
                changes['specialization'] = spec

        with db_cursor() as c:
            c.execute(f'SELECT * FROM {table} WHERE {key}=%s FOR UPDATE', (aid,))
            account = c.fetchone()
            if not account:
                raise HTTPException(401, 'Account not found')
            # Recheck the session inside the transaction after locking the account.
            c.execute('SELECT token_hash FROM sessions WHERE token_hash=%s AND account_id=%s AND role=%s AND expires_at > UTC_TIMESTAMP() FOR UPDATE',
                      (session['token_hash'], aid, role))
            if not c.fetchone():
                raise HTTPException(401, 'Invalid or expired session')
            credential_change = data.new_password is not None
            if credential_change:
                if not data.current_password:
                    raise HTTPException(403, 'Current password required')
                try:
                    hasher.verify(account['password_hash'], data.current_password)
                except (VerificationError, InvalidHashError):
                    raise HTTPException(403, 'Current password is incorrect')
                if data.new_password is not None:
                    changes['password_hash'] = hasher.hash(data.new_password)
            assignments = ', '.join(f'{column}=%s' for column in changes)
            c.execute(f'UPDATE {table} SET {assignments} WHERE {key}=%s', (*changes.values(), aid))
            if credential_change:
                c.execute('DELETE FROM sessions WHERE account_id=%s AND role=%s', (aid, role))
        return {'profile_completed': True, 'reauthenticate': credential_change}

    @router.post('/users/me/account/delete')
    def delete_account(data: AccountDelete, session=Depends(get_current_session)):
        # Only patients may delete their own account; no account ID is accepted from the client.
        if session['role'] != 'patient':
            raise HTTPException(403, 'Patient account required')
        if data.confirm is not True:
            raise HTTPException(422, 'Confirmation required')
        pid = session['account_id']
        # db_cursor commits all deletes together or rolls back on any error.
        with db_cursor() as c:
            c.execute('SELECT password_hash FROM patient WHERE patient_id=%s FOR UPDATE', (pid,))
            account = c.fetchone()
            if not account:
                raise HTTPException(401, 'Account not found')
            c.execute('SELECT token_hash FROM sessions WHERE token_hash=%s AND account_id=%s AND role=%s AND expires_at > UTC_TIMESTAMP() FOR UPDATE',
                      (session['token_hash'], pid, 'patient'))
            if not c.fetchone():
                raise HTTPException(401, 'Invalid or expired session')
            try:
                hasher.verify(account['password_hash'], data.current_password)
            except (VerificationError, InvalidHashError):
                raise HTTPException(403, 'Current password is incorrect')
            # Lock bookings to prevent concurrent modifications while removing their dependent rows.
            c.execute('SELECT booking_id FROM bookings WHERE patient_id=%s FOR UPDATE', (pid,))
            c.fetchall()
            c.execute('DELETE m FROM chat_messages m JOIN bookings b ON b.booking_id=m.booking_id WHERE b.patient_id=%s', (pid,))
            c.execute('DELETE m FROM admin_monitoring m JOIN bookings b ON b.booking_id=m.booking_id WHERE b.patient_id=%s', (pid,))
            c.execute('DELETE FROM medical_reports WHERE patient_id=%s', (pid,))
            c.execute('DELETE FROM bookings WHERE patient_id=%s', (pid,))
            c.execute('DELETE FROM sessions WHERE account_id=%s AND role=%s', (pid, 'patient'))
            c.execute('DELETE FROM patient WHERE patient_id=%s', (pid,))
        return {'deleted': True}

    app.include_router(router)
