"""
Cal.com MCP Integration
=======================
Connects to the Cal.com MCP server via SSE transport using langchain-mcp-adapters.

Environment variables:
  CALCOM_API_KEY   – Your Cal.com API key (required to enable this module)
  CALCOM_MCP_URL   – MCP server URL (default: https://mcp.cal.com/sse)
"""

import os
import logging
import asyncio
import concurrent.futures
from typing import Any, Optional

logger = logging.getLogger(__name__)

CALCOM_API_KEY = os.getenv("CALCOM_API_KEY", "")
CALCOM_MCP_URL = os.getenv("CALCOM_MCP_URL", "https://mcp.cal.com/sse")


def is_calcom_configured() -> bool:
    """Return True when the Cal.com API key is present."""
    return bool(CALCOM_API_KEY)


def _mcp_config() -> dict:
    """Build the MultiServerMCPClient config for Cal.com."""
    return {
        "calcom": {
            "transport": "sse",
            "url": CALCOM_MCP_URL,
            "headers": {
                "Authorization": f"Bearer {CALCOM_API_KEY}",
            },
        }
    }


# ── Low-level async helpers ──────────────────────────────────────────────────

async def _list_tools_async() -> list:
    from langchain_mcp_adapters.client import MultiServerMCPClient

    async with MultiServerMCPClient(_mcp_config()) as client:
        tools = client.get_tools()
        logger.info(f"Cal.com MCP tools available: {[t.name for t in tools]}")
        return tools


async def _invoke_async(tool_name: str, tool_input: dict) -> Any:
    from langchain_mcp_adapters.client import MultiServerMCPClient

    async with MultiServerMCPClient(_mcp_config()) as client:
        tools = client.get_tools()
        found = next((t for t in tools if t.name == tool_name), None)
        if found is None:
            available = [t.name for t in tools]
            raise ValueError(
                f"Cal.com MCP tool '{tool_name}' not found. "
                f"Available tools: {available}"
            )
        logger.info(f"Invoking Cal.com MCP tool '{tool_name}' | input={tool_input}")
        result = await found.ainvoke(tool_input)
        logger.debug(f"Cal.com MCP '{tool_name}' result: {result}")
        return result


# ── Thread-safe bridge for synchronous LangGraph nodes ──────────────────────

def _run_in_thread(coro) -> Any:
    """
    Run an async coroutine from a synchronous context (e.g. inside a LangGraph
    node) without conflicting with the running FastAPI event loop.
    """
    with concurrent.futures.ThreadPoolExecutor(max_workers=1) as pool:
        future = pool.submit(asyncio.run, coro)
        return future.result(timeout=30)


def get_calcom_tools_sync() -> list:
    """Synchronous: return the list of Cal.com MCP tool objects."""
    if not is_calcom_configured():
        logger.warning("CALCOM_API_KEY not set – Cal.com MCP unavailable.")
        return []
    try:
        return _run_in_thread(_list_tools_async())
    except Exception as e:
        logger.error(f"Failed to fetch Cal.com MCP tools: {e}")
        return []


def invoke_calcom_tool_sync(tool_name: str, tool_input: dict) -> Any:
    """Synchronous: invoke a Cal.com MCP tool by name."""
    if not is_calcom_configured():
        raise ValueError("CALCOM_API_KEY is not configured.")
    return _run_in_thread(_invoke_async(tool_name, tool_input))


# ── Async helpers for FastAPI endpoints ─────────────────────────────────────

async def list_event_types() -> list:
    """List all Cal.com event types via MCP."""
    result = await _invoke_async("list_event_types", {})
    # Normalise: the MCP tool may return a dict or a list
    if isinstance(result, dict):
        return result.get("event_types", result.get("eventTypes", [result]))
    if isinstance(result, list):
        return result
    return [result]


async def check_availability(
    username: str,
    event_type_slug: str,
    start_time: str,
    end_time: str,
) -> dict:
    """
    Check availability for a Cal.com user and event type.

    :param username:        Cal.com username of the host (doctor)
    :param event_type_slug: Slug of the event type (e.g. "30min")
    :param start_time:      ISO-8601 UTC start of the search window
    :param end_time:        ISO-8601 UTC end of the search window
    """
    return await _invoke_async(
        "get_availability",
        {
            "username": username,
            "eventTypeSlug": event_type_slug,
            "startTime": start_time,
            "endTime": end_time,
        },
    )


async def create_booking(
    event_type_id: int,
    start: str,
    attendee_name: str,
    attendee_email: str,
    attendee_timezone: str = "UTC",
    reason: Optional[str] = None,
) -> dict:
    """
    Create a Cal.com booking via MCP.

    :param event_type_id:     Cal.com event type ID
    :param start:             ISO-8601 UTC start time of the booking
    :param attendee_name:     Patient's full name
    :param attendee_email:    Patient's email address
    :param attendee_timezone: Patient's timezone (default: UTC)
    :param reason:            Consultation reason (stored as metadata)
    """
    payload: dict = {
        "eventTypeId": event_type_id,
        "start": start,
        "attendee": {
            "name": attendee_name,
            "email": attendee_email,
            "timeZone": attendee_timezone,
        },
    }
    if reason:
        payload["metadata"] = {"consultationReason": reason}

    return await _invoke_async("create_booking", payload)


async def get_bookings(status: Optional[str] = None) -> list:
    """
    Retrieve Cal.com bookings, optionally filtered by status.

    :param status: One of "upcoming", "recurring", "past", "cancelled"
    """
    payload: dict = {}
    if status:
        payload["status"] = status
    result = await _invoke_async("get_bookings", payload)
    if isinstance(result, list):
        return result
    if isinstance(result, dict):
        return result.get("bookings", [])
    return []


async def cancel_booking(booking_uid: str, reason: Optional[str] = None) -> dict:
    """
    Cancel a Cal.com booking via MCP.

    :param booking_uid: Cal.com booking UID
    :param reason:      Optional cancellation reason
    """
    payload: dict = {"bookingId": booking_uid}
    if reason:
        payload["cancellationReason"] = reason
    return await _invoke_async("cancel_booking", payload)


async def reschedule_booking(
    booking_uid: str,
    new_start: str,
    reason: Optional[str] = None,
) -> dict:
    """
    Reschedule a Cal.com booking to a new start time.

    :param booking_uid: Cal.com booking UID
    :param new_start:   ISO-8601 UTC new start time
    :param reason:      Optional reschedule reason
    """
    payload: dict = {"bookingId": booking_uid, "start": new_start}
    if reason:
        payload["reschedulingReason"] = reason
    return await _invoke_async("reschedule_booking", payload)
