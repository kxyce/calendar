import { dayLabels, type CalendarDay } from "./calendarData";

export function CalendarGrid({ days, pending, onClaim }: {
  days: CalendarDay[];
  pending: boolean;
  onClaim: (day: number) => void;
}) {
  return (
    <ol className="calendar-grid" aria-label="Cases du calendrier">
      {days.map(({ day, state }) => (
        <li key={day} title={`Jour ${day} — ${dayLabels[state]}`}>
          <button
            type="button"
            className="calendar-day"
            data-day={day}
            data-state={state}
            disabled={state !== "available" || pending}
            aria-label={`Jour ${day} — ${dayLabels[state]}`}
            onClick={() => onClaim(day)}
          >
            <span className="calendar-prop" aria-hidden="true">
              <span className="calendar-prop-top" />
              <span className="calendar-prop-body" />
            </span>
            <span className="calendar-day-number" aria-hidden="true">{day}</span>
            {state === "claimed" && <span className="calendar-day-check" aria-hidden="true">✓</span>}
          </button>
        </li>
      ))}
    </ol>
  );
}
