import { useState } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import "./Recommendation.css";

// Backend URL from environment variable
const BACKEND_URL = import.meta.env.VITE_BACKEND_URL;

export default function Recommendation() {
  const location = useLocation();
  const navigate = useNavigate();
  const {
    recommended_specialists = [],
    doctors = [],
    prognosis = "",
    calcom_event_types = [],
    calcom_enabled = false,
  } = location.state || {};

  // Cal.com booking modal state
  const [calcomModal, setCalcomModal] = useState(null); // { doctor }
  const [calcomForm, setCalcomForm] = useState({
    event_type_id: "",
    start: "",
    attendee_name: "",
    attendee_email: "",
    attendee_timezone: Intl.DateTimeFormat().resolvedOptions().timeZone || "UTC",
    reason: "",
  });
  const [calcomLoading, setCalcomLoading] = useState(false);
  const [calcomError, setCalcomError]     = useState("");

  // ── Cal.com booking handler ───────────────────────────────────────────────
  const openCalcomModal = (doctor) => {
    setCalcomError("");
    setCalcomForm((prev) => ({
      ...prev,
      event_type_id: calcom_event_types.length > 0 ? String(calcom_event_types[0].id) : "",
      reason: `Consultation with ${doctor.name} – ${doctor.specialization}`,
    }));
    setCalcomModal({ doctor });
  };

  const handleCalcomBook = async (e) => {
    e.preventDefault();
    if (!calcomForm.event_type_id || !calcomForm.start || !calcomForm.attendee_name || !calcomForm.attendee_email) {
      setCalcomError("Please fill in all required fields.");
      return;
    }
    setCalcomLoading(true);
    setCalcomError("");
    try {
      const res = await fetch(`${BACKEND_URL}/calcom/book`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          event_type_id: parseInt(calcomForm.event_type_id),
          start: calcomForm.start,
          attendee_name: calcomForm.attendee_name,
          attendee_email: calcomForm.attendee_email,
          attendee_timezone: calcomForm.attendee_timezone,
          reason: calcomForm.reason || undefined,
        }),
      });
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.detail || "Booking failed");
      }
      const data = await res.json();
      const booking = data.booking || {};
      const payload = {
        patientName: calcomForm.attendee_name,
        doctor: calcomModal.doctor.name,
        hospital: calcomModal.doctor.hospital,
        bookingId: booking.uid || booking.id || "CAL-" + Date.now(),
        date: calcomForm.start.split("T")[0],
        time: calcomForm.start.split("T")[1]?.replace("Z", "") || "",
        calcomBookingUrl: booking.meetingUrl || booking.videoCallUrl || null,
        calcomSource: true,
      };
      setCalcomModal(null);
      navigate(`/success?data=${encodeURIComponent(JSON.stringify(payload))}`);
    } catch (err) {
      setCalcomError(err.message);
    } finally {
      setCalcomLoading(false);
    }
  };

  // ── Internal (Razorpay) booking handler ───────────────────────────────────
  const handlePayment = (doctor) => {
    const options = {
      key: "Your Key here",
      amount: doctor.fees * 100,
      currency: "INR",
      name: "Healthcare Assistant",
      description: `Consultation with Dr. ${doctor.name}`,
      handler: async function () {
        try {
          const userId = localStorage.getItem("user_id");

          const response = await fetch(`${BACKEND_URL}/appointments`, {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
            },
            body: JSON.stringify({
              patient_id: parseInt(userId),
              doctor_id: doctor.doctor_id,
              slot_id: doctor.slot_id,
              reason: "Booked via AI Assistant"
            }),
          });

          const data = await response.json();

          const patientDetails = await fetch(`${BACKEND_URL}/patient-details/${userId}`);
          const patientData = await patientDetails.json();

          const payload = {
            patientName: patientData.name,
            doctor: doctor.name,
            hospital: doctor.hospital,
            bookingId: `BOOK-${data.appointment_id}`,
            date: doctor.next_available_date,
            time: doctor.start_time
          };
          const encoded = encodeURIComponent(JSON.stringify(payload));
          navigate(`/success?data=${encoded}`);
        } catch (err) {
          console.error("Appointment creation failed:", err);
        }
      },
      prefill: {
        name: "Amruta Hegde",
        email: "amruta@example.com",
        contact: "9999999999",
      },
      theme: {
        color: "#0d6efd",
      },
    };

    const rzp = new window.Razorpay(options);
    rzp.open();
  };

  function formatDateTime(dateString, timeString) {
    if (!dateString || !timeString) return "Not available";

    const date = new Date(`${dateString}T${timeString}`);
    const dayOfWeek = date.toLocaleDateString("en-GB", { weekday: "short" });
    const dateFormatted = date.toLocaleDateString("en-GB");
    const timeFormatted = date.toLocaleTimeString("en-GB", {
      hour: "2-digit",
      minute: "2-digit",
      hour12: true,
    });

    return `${dayOfWeek} ${dateFormatted} at ${timeFormatted}`;
  }

  return (
    <div className="recommendation-container">
      <h2 className="recommendation-heading">Consult Recommendation</h2>

      {prognosis && (
        <div className="prognosis-section" style={{ backgroundColor: '#f0f7ff', padding: '15px', borderRadius: '8px', marginBottom: '20px', borderLeft: '5px solid #007bff' }}>
          <h3 style={{ margin: '0 0 10px 0', color: '#0056b3' }}>🔍 Possible Prognosis</h3>
          <p style={{ fontStyle: 'italic', lineHeight: '1.5', color: '#333' }}>{prognosis}</p>
        </div>
      )}

      {recommended_specialists.length > 0 ? (
        <>
          <p className="recommendation-text">
            Based on your symptoms, we recommend consulting one of the following specialists:
          </p>
          <ul className="specialist-list">
            {recommended_specialists.map((spec, idx) => (
              <li key={idx}>{spec}</li>
            ))}
          </ul>
        </>
      ) : (
        <p className="warning-text">⚠️ No specialist recommendations available.</p>
      )}

      {doctors.length > 0 ? (
        <div className="doctor-card-container">
          {doctors.map((doc, index) => (
            <div className="doctor-card" key={index}>
              <div className="doctor-info">
                <p className="doctor-name">👨‍⚕️ {doc.name}</p>
                <p><strong>📘 Specialization:</strong> {doc.specialization}</p>
                <p><strong>🏥 Hospital:</strong> {doc.hospital}</p>
                <p><strong>⭐ Rating:</strong> {doc.rating} / 5</p>
                <p><strong>💰 Fee:</strong> ₹{doc.fees}</p>
                <p><strong>📅 Next Slot:</strong> {formatDateTime(doc.next_available_date, doc.start_time)}</p>
              </div>
              <div className="doctor-actions">
                <button className="book-btn" onClick={() => handlePayment(doc)}>
                  Book Appointment
                </button>
                {calcom_enabled && (
                  <button
                    className="book-btn calcom-btn"
                    onClick={() => openCalcomModal(doc)}
                    style={{ marginTop: "0.5rem", backgroundColor: "#0070f3" }}
                  >
                    📅 Schedule via Cal.com
                  </button>
                )}
              </div>
            </div>
          ))}
        </div>
      ) : (
        <p className="warning-text">No doctors available for the selected specialists.</p>
      )}

      {/* ── Cal.com Booking Modal ──────────────────────────────────────── */}
      {calcomModal && (
        <div className="calcom-overlay" onClick={() => setCalcomModal(null)}>
          <div className="calcom-modal" onClick={(e) => e.stopPropagation()}>
            <h3>📅 Schedule via Cal.com</h3>
            <p style={{ marginBottom: "1rem", color: "#555" }}>
              Booking with <strong>{calcomModal.doctor.name}</strong> – {calcomModal.doctor.specialization}
            </p>

            {calcom_event_types.length > 0 && (
              <div className="calcom-field">
                <label>Event Type</label>
                <select
                  value={calcomForm.event_type_id}
                  onChange={(e) => setCalcomForm((p) => ({ ...p, event_type_id: e.target.value }))}
                >
                  {calcom_event_types.map((et) => (
                    <option key={et.id} value={et.id}>
                      {et.title || et.slug} {et.length ? `(${et.length} min)` : ""}
                    </option>
                  ))}
                </select>
              </div>
            )}

            <form onSubmit={handleCalcomBook}>
              <div className="calcom-field">
                <label>Your Name *</label>
                <input
                  type="text"
                  required
                  value={calcomForm.attendee_name}
                  onChange={(e) => setCalcomForm((p) => ({ ...p, attendee_name: e.target.value }))}
                  placeholder="Full name"
                />
              </div>
              <div className="calcom-field">
                <label>Your Email *</label>
                <input
                  type="email"
                  required
                  value={calcomForm.attendee_email}
                  onChange={(e) => setCalcomForm((p) => ({ ...p, attendee_email: e.target.value }))}
                  placeholder="email@example.com"
                />
              </div>
              <div className="calcom-field">
                <label>Appointment Date &amp; Time *</label>
                <input
                  type="datetime-local"
                  required
                  value={calcomForm.start}
                  onChange={(e) => {
                    // Convert local datetime to ISO-8601 UTC string
                    const iso = new Date(e.target.value).toISOString();
                    setCalcomForm((p) => ({ ...p, start: iso }));
                  }}
                />
              </div>
              <div className="calcom-field">
                <label>Reason for Visit</label>
                <input
                  type="text"
                  value={calcomForm.reason}
                  onChange={(e) => setCalcomForm((p) => ({ ...p, reason: e.target.value }))}
                  placeholder="Brief description of your concern"
                />
              </div>

              {calcomError && (
                <p style={{ color: "#c0392b", marginTop: "0.5rem" }}>{calcomError}</p>
              )}

              <div className="calcom-actions">
                <button type="button" className="calcom-cancel-btn" onClick={() => setCalcomModal(null)}>
                  Cancel
                </button>
                <button type="submit" className="calcom-submit-btn" disabled={calcomLoading}>
                  {calcomLoading ? "Booking…" : "Confirm Booking"}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
