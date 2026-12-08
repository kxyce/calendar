Config = {
  -- Choisir une cle de Calendars : 'noel' ou 'halloween'.
  ActiveCalendar = 'noel',

  Calendars = {
    noel = {
      label = "Calendrier de l'Avent",
      theme = 'christmas',
      days = 31,
      -- Date de debut annuelle au format MM-JJ, a la place de startDate.
      annualStart = '12-01',
      rewards = {
        [1] = {
          { type = 'item', item = 'water', count = 2 },
        },
        [6] = {
          { type = 'item', item = 'bread', count = 3 },
        },
        [24] = {
          { type = 'item', item = 'water', count = 5 },
          { type = 'item', item = 'bandage', count = 5 },
        },
      },
    },

    halloween = {
      label = "Calendrier d'Halloween",
      theme = 'halloween',
      days = 31,
      annualStart = '10-01',
      rewards = {
        [25] = {
          { type = 'item', item = 'water', count = 2 },
        },
        [28] = {
          { type = 'money', amount = 500 },
        },
        [31] = {
          { type = 'coins', amount = 25 },
        },
      },
    },
  },
}

-- Les cles de rewards sont les numeros de jour, de 1 a days.
-- Un jour absent de rewards ne contient aucune recompense.
-- Une journee peut melanger plusieurs types de recompense.
-- item utilise item (identifiant dans l'inventaire) et count (quantite).
-- money et coins utilisent amount (montant).
