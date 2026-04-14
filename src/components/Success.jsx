import { useEffect, useState } from "react";
import "./Success.css";

export default function Success() {
  const [data, setData] = useState({
    patientName: "",
    doctor: "",
    hospital: "",
    bookingId: "",
    date: "",
    time: "",
    calcomBookingUrl: null,
    calcomSource: false,
  });

  useEffect(() => {
    const params = new URLSearchParams(window.location.search);
    const queryData = JSON.parse(params.get("data"));
    setData(queryData);
  }, []);

  return (
    <div className="success-container">
      <h2 className="success-title">✔ Appointment Confirmed</h2>
      <p className="success-message">Your appointment has been successfully booked!</p>

      {data.calcomSource && (
        <div style={{
          background: "#e8f4fd",
          border: "1px solid #0070f3",
          borderRadius: "8px",
          padding: "0.75rem 1rem",
          marginBottom: "1.2rem",
          display: "flex",
          alignItems: "center",
          gap: "0.5rem",
        }}>
          <span style={{ fontSize: "1.2rem" }}>📅</span>
          <span>Scheduled via <strong>Cal.com</strong></span>
          {data.calcomBookingUrl && (
            <a
              href={data.calcomBookingUrl}
              target="_blank"
              rel="noopener noreferrer"
              style={{ marginLeft: "auto", color: "#0070f3", fontWeight: 600 }}
            >
              Join / Manage →
            </a>
          )}
        </div>
      )}

      <div className="summary-box">
        <div className="summary-column">
          <h3>Appointment Summary</h3>
          <p><strong>Patient Name:</strong> {data.patientName}</p>
          <p><strong>Doctor:</strong> {data.doctor}</p>
          <p><strong>Hospital/Clinic:</strong> {data.hospital}</p>
          <p><strong>Booking ID:</strong> {data.bookingId}</p>
          {data.date && <p><strong>Date:</strong> {data.date}</p>}
          {data.time && <p><strong>Time:</strong> {data.time}</p>}
        </div>

        <div className="summary-column">
          <h3>Additional Information</h3>
          <p><strong>Check-in Time:</strong> Tomorrow, 9:45 AM</p>
          <p><strong>Required Document:</strong> Valid ID Proof</p>
          <p><strong>Support Contact:</strong> 1800-123-456</p>
        </div>
      </div>

      <div className="action-buttons">
        <button>Download Appointment Slip</button>
        {data.calcomBookingUrl ? (
          <a
            href={data.calcomBookingUrl}
            target="_blank"
            rel="noopener noreferrer"
          >
            <button>Manage on Cal.com</button>
          </a>
        ) : (
          <button>Add to Calendar</button>
        )}
        <button>Reschedule</button>
      </div>
    </div>
  );
}
