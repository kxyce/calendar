import { useEffect, useState } from "react";
import { useNuiEvent } from "../../hooks/useNuiEvent";
import { useVisibility } from "../../providers/VisibilityProvider";
import { fetchNui } from "../../utils/fetchNui";
import { CalendarGrid } from "./CalendarGrid";
import { claimMessages, themes, type CalendarData } from "./calendarData";
import "./Calendar.css";

type Snapshot = CalendarData | { unavailable: true };

export function Calendar() {
  const { visible } = useVisibility();
  const [snapshot, setSnapshot] = useState<Snapshot | null>(null);
  const [message, setMessage] = useState("");
  const [pending, setPending] = useState(false);

  useNuiEvent<Snapshot>("calendarData", setSnapshot);
  useNuiEvent<string>("claimResult", (status) => {
    setPending(false);
    setMessage(claimMessages[status] ?? "La demande a échoué.");
    if (status !== "eligible") requestCalendar();
  });

  function requestCalendar() {
    void fetchNui("getCalendar").catch(() => setSnapshot({ unavailable: true }));
  }

  useEffect(() => {
    if (visible) requestCalendar();
  }, [visible]);

  useEffect(() => {
    if (!pending) return;
    const timeout = window.setTimeout(() => {
      setPending(false);
      setMessage("Le serveur n’a pas répondu. Réessaie dans un instant.");
    }, 5000);
    return () => window.clearTimeout(timeout);
  }, [pending]);

  function closeCalendar() {
    void fetchNui("hideFrame");
  }

  function claimDay(day: number) {
    setPending(true);
    setMessage("");
    void fetchNui("claimReward", { day }).catch(() => {
      setPending(false);
      setMessage("Impossible d’envoyer la demande.");
    });
  }

  if (!visible) return null;
  const calendar = snapshot && "days" in snapshot ? snapshot : null;
  const theme = calendar?.theme && themes[calendar.theme] ? calendar.theme : "neutral";
  const { art, name } = themes[theme];
  const today = calendar?.days.find(({ state }) => state === "available");

  return (
    <div className="calendar-overlay">
      <section className="calendar-panel" data-theme={theme} role="dialog" aria-modal="true" aria-labelledby="calendar-title">
        {art && <img className="calendar-art" src={art} alt="" />}
        <aside className="calendar-hero">
          <div className="calendar-heading">
            <span className="calendar-season">{name}</span>
            <h1 id="calendar-title">{calendar?.label ?? "Calendrier"}</h1>
          </div>
        </aside>
        <div className="calendar-content">
          <header className="calendar-top">
            <div>
              <h2>{theme === "halloween" ? "Le champ de citrouilles" : "Les cadeaux du jour"}</h2>
              {calendar && <p>{today ? `Ouvre le numéro ${today.day} !` : "Reviens un jour avec une récompense."}</p>}
            </div>
            <button type="button" className="calendar-close" aria-label="Fermer le calendrier" onClick={closeCalendar}>×</button>
          </header>
          {calendar ? (
            <CalendarGrid days={calendar.days} pending={pending} onClaim={claimDay} />
          ) : (
            <p className="calendar-notice">{snapshot ? "Calendrier indisponible." : "Chargement du calendrier…"}</p>
          )}
          <p className="calendar-feedback" role="status">{pending ? "Vérification en cours…" : message}</p>
        </div>
      </section>
    </div>
  );
}
