
import secrets
import hashlib
import time

from datetime import date
from threading import Lock
from typing import Literal
from contextlib import contextmanager, closing

from fastapi import FastAPI, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

from pydantic import BaseModel, Field

from argon2 import PasswordHasher
from argon2.exceptions import VerificationError, InvalidHashError

from mysql.connector import IntegrityError
from database import get_connection


app = FastAPI(
    title="Physiotherapy Facilities API",
    description="Harakeh Software"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:3000",
        "http://127.0.0.1:3000"
    ],
    allow_methods=["GET", "POST", "PATCH"],
    allow_headers=["Content-Type", "Authorization"]
)

password_hasher = PasswordHasher()
security = HTTPBearer(auto_error=False)

ACCOUNT_TABLES = {
    "patient": ("patient", "patient_id"),
    "doctor": ("doctor", "doctor_id"),
    "admin": ("admin", "admin_id")
}


@contextmanager
def db_cursor():
    with closing(get_connection()) as connection:
        with closing(connection.cursor(dictionary=True)) as cursor:
            try:
                yield cursor
                connection.commit()
            except Exception:
                connection.rollback()
                raise


# Request Models

class RegisterRequest(BaseModel):
    national_id: str = Field(pattern=r"^[0-9]{10}$")
    password: str = Field(min_length=8, max_length=128)


class LoginRequest(BaseModel):
    national_id: str = Field(pattern=r"^[0-9]{10}$")
    password: str = Field(min_length=1, max_length=128)
    role: Literal["patient", "doctor", "admin"]


class ProfileRequest(BaseModel):

    first_name: str | None = Field(
        default=None,
        max_length=50
    )

    last_name: str | None = Field(
        default=None,
        max_length=50
    )

    phone_number: str = Field(
        pattern=r"^(07[0-9]{8}|\+9627[0-9]{8})$"
    )

    date_of_birth: date | None = None

    gender: Literal["Male", "Female"] | None = None

    medical_status: str | None = Field(
        default=None,
        max_length=2000
    )


# Profile Completion

def profile_completed(account, role):

    if role == "patient":

        return bool(
            (account.get("first_name") or "").strip()
            and (account.get("last_name") or "").strip()
            and account.get("phone_number")
            and account.get("date_of_birth")
            and account.get("gender")
        )

    return bool(account.get("phone_number"))


# Session Management


def hash_token(token):
    return hashlib.sha256(token.encode()).hexdigest()


def create_session(account_id, role):

    token = secrets.token_urlsafe(32)

    duration = 30 if role == "patient" else 1

    with db_cursor() as cursor:

        cursor.execute("""
            DELETE FROM sessions
            WHERE expires_at <= UTC_TIMESTAMP()
        """)

        cursor.execute("""
            INSERT INTO sessions (
                token_hash,
                account_id,
                role,
                expires_at
            )
            VALUES (
                %s,
                %s,
                %s,
                TIMESTAMPADD(DAY, %s, UTC_TIMESTAMP())
            )
        """, (
            hash_token(token),
            account_id,
            role,
            duration
        ))

    return token


def get_current_session(
    credentials: HTTPAuthorizationCredentials = Depends(security)
):

    if credentials is None:
        raise HTTPException(
            401, "Authentication required"
        )

    token_hash = hash_token(credentials.credentials)

    with db_cursor() as cursor:

        cursor.execute("""
            SELECT token_hash, account_id, role
            FROM sessions
            WHERE token_hash = %s
            AND expires_at > UTC_TIMESTAMP()
        """, (token_hash,))

        session = cursor.fetchone()

    if session is None:
        raise HTTPException(
            401, "Invalid or expired session"
        )

    return session

@app.get("/")
def home():

    return {
        "application": "Physiotherapy Facilities",
        "developer": "Harakeh Software",
        "status": "Running"
    }


# Register

@app.post("/auth/register", status_code=201)
def register(data: RegisterRequest):

    hashed_password = password_hasher.hash(data.password)

    with db_cursor() as cursor:

        try:
            cursor.execute("""
                INSERT INTO patient (
                    national_id,
                    password_hash
                )
                VALUES (%s, %s)
            """, (
                data.national_id,
                hashed_password
            ))

        except IntegrityError as error:

            if error.errno == 1062:

                raise HTTPException(
                    409,
                    "National ID already registered"
                )

            raise

        patient_id = cursor.lastrowid

    token = create_session(patient_id, "patient")

    return {
        "access_token": token,
        "token_type": "bearer",
        "role": "patient",
        "profile_completed": False
    }


# Login

@app.post("/auth/login")
def login(data: LoginRequest):

    table, id_column = ACCOUNT_TABLES[data.role]

    with db_cursor() as cursor:

        cursor.execute(f"""
            SELECT *
            FROM {table}
            WHERE national_id = %s
        """, (data.national_id,))

        account = cursor.fetchone()

    if account is None:

        raise HTTPException(
            401,
            "Invalid login information"
        )

    try:

        password_hasher.verify(
            account["password_hash"],
            data.password
        )

    except (VerificationError, InvalidHashError):

        raise HTTPException(
            401,
            "Invalid login information"
        )

    token = create_session(
        account[id_column],
        data.role
    )

    return {
        "access_token": token,
        "token_type": "bearer",
        "role": data.role,

        "profile_completed": profile_completed(
            account,
            data.role
        )
    }


# Get Profile

@app.get("/users/me")
def get_profile(
    session: dict = Depends(get_current_session)
):

    role = session["role"]

    table, id_column = ACCOUNT_TABLES[role]

    with db_cursor() as cursor:

        cursor.execute(f"""
            SELECT *
            FROM {table}
            WHERE {id_column} = %s
        """, (session["account_id"],))

        account = cursor.fetchone()

    if account is None:

        raise HTTPException(
            401,
            "Account not found"
        )

    account.pop("password_hash", None)

    account["role"] = role

    account["profile_completed"] = profile_completed(
        account,
        role
    )

    return account


# Update Profile

@app.patch("/users/me")
def update_profile(
    data: ProfileRequest,
    session: dict = Depends(get_current_session)
):

    role = session["role"]

    table, id_column = ACCOUNT_TABLES[role]

    phone = data.phone_number

    if phone.startswith("07"):
        phone = "+962" + phone[1:]

    with db_cursor() as cursor:

        cursor.execute(f"""
            SELECT {id_column}
            FROM {table}
            WHERE {id_column} = %s
        """, (session["account_id"],))

        if cursor.fetchone() is None:

            raise HTTPException(
                401,
                "Account not found"
            )

        if role == "patient":

            if not all([
                data.first_name and data.first_name.strip(),
                data.last_name and data.last_name.strip(),
                data.date_of_birth,
                data.gender
            ]):

                raise HTTPException(
                    422,
                    "Complete all required fields"
                )

            if not date(1900, 1, 1) <= data.date_of_birth <= date.today():

                raise HTTPException(
                    422,
                    "Invalid date of birth"
                )

            cursor.execute("""
                UPDATE patient
                SET first_name = %s,
                    last_name = %s,
                    phone_number = %s,
                    date_of_birth = %s,
                    gender = %s,
                    medical_status = %s
                WHERE patient_id = %s
            """, (
                data.first_name.strip(),
                data.last_name.strip(),
                phone,
                data.date_of_birth,
                data.gender,
                data.medical_status,
                session["account_id"]
            ))

        else:

            cursor.execute(f"""
                UPDATE {table}
                SET phone_number = %s
                WHERE {id_column} = %s
            """, (
                phone,
                session["account_id"]
            ))

    return {
        "message": "Information saved successfully",
        "profile_completed": True
    }


# Logout

@app.post("/auth/logout")
def logout(
    session: dict = Depends(get_current_session)
):

    with db_cursor() as cursor:

        cursor.execute("""
            DELETE FROM sessions
            WHERE token_hash = %s
        """, (session["token_hash"],))

    return {
        "message": "Logout successful"
    }
from patient_routes import install_patient_routes

install_patient_routes(
    app,
    db_cursor,
    get_current_session,
    profile_completed
)
from doctor_routes import install_doctor_routes

install_doctor_routes(
    app,
    db_cursor,
    get_current_session,
    profile_completed
)
from admin_routes import install_admin_routes

install_admin_routes(
    app,
    db_cursor,
    get_current_session,
    profile_completed
)
from account_routes import install_account_routes

install_account_routes(
    app,
    db_cursor,
    get_current_session,
    profile_completed
)