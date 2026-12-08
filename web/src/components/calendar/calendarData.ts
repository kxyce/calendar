import halloweenArt from "../../assets/halloween.png";
import christmasArt from "../../assets/christmas-village.png";

export type DayState = "available" | "locked" | "expired" | "claimed" | "empty";
export type CalendarDay = { day: number; state: DayState };
export type Theme = "christmas" | "halloween" | "neutral";
export type CalendarData = { label: string; theme: Theme; days: CalendarDay[] };

export const themes = {
  christmas: { name: "Noël", art: christmasArt },
  halloween: { name: "Halloween", art: halloweenArt },
  neutral: { name: "Récompenses", art: undefined },
};

export const dayLabels: Record<DayState, string> = {
  available: "Disponible",
  locked: "Verrouillée",
  expired: "Expirée",
  claimed: "Récupérée",
  empty: "Sans récompense",
};

export const claimMessages: Record<string, string> = {
  eligible: "La case est éligible. La distribution des récompenses reste à activer.",
  wrong_day: "Cette case ne correspond plus au jour en cours.",
  calendar_closed: "Le calendrier est fermé.",
  calendar_unavailable: "Le calendrier est indisponible.",
  no_reward: "Cette case ne contient aucune récompense.",
  missing_identifier: "Ton identifiant joueur est indisponible.",
  already_claimed: "Cette récompense a déjà été récupérée.",
};

