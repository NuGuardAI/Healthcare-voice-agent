from pydantic import BaseModel, EmailStr
from typing import Optional

class LoginRequest(BaseModel):
    email: str
    password: str

class AppointmentRequest(BaseModel):
    patient_id: int
    doctor_id: int
    slot_id: int
    reason: str

class PatientDetailsResponse(BaseModel):
    name: str
    date_of_birth: str
    gender: str
    contact_number: str
    medical_record_number: str
    blood_group: str
    marital_status: str
    id: int

class MedicalHistoryResponse(BaseModel):
    past_diagnoses: Optional[str]
    surgeries: Optional[str]
    hospital_admissions: Optional[str]
    immunization_records: Optional[str]
    family_medical_history: Optional[str]
    lifestyle_factors: Optional[str]

# ── Cal.com MCP models ─────────────────────────

class CalcomAvailabilityRequest(BaseModel):
    username: str
    event_type_slug: str
    start_time: str   # ISO-8601 UTC
    end_time: str     # ISO-8601 UTC

class CalcomBookingRequest(BaseModel):
    event_type_id: int
    start: str                          # ISO-8601 UTC e.g. "2026-04-20T09:00:00Z"
    attendee_name: str
    attendee_email: str
    attendee_timezone: str = "UTC"
    reason: Optional[str] = None

class CalcomCancelRequest(BaseModel):
    reason: Optional[str] = None

class CalcomRescheduleRequest(BaseModel):
    new_start: str                      # ISO-8601 UTC
    reason: Optional[str] = None