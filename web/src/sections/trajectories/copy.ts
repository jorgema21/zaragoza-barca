export const trajectoryCopy = {
  es: {
    title: 'Trayectorias',
    caption: 'Puestos en liga desde 2012/13',
    clubAndSeason: 'Club y temporada',
    division: 'Categoría',
    position: 'Puesto',
    group: 'Grupo',
    inProgress: 'En curso',
    positionOf: (position: number, total: number) => `${position} de ${total}`,
    divisionNames: {
      'Primera División': 'Primera División',
      'Segunda División': 'Segunda División',
      'Primera Federación': 'Primera Federación',
    },
  },
  'en-GB': {
    title: 'League journeys',
    caption: 'League positions since 2012/13',
    clubAndSeason: 'Club and season',
    division: 'Division',
    position: 'Position',
    group: 'Group',
    inProgress: 'Season in progress',
    positionOf: (position: number, total: number) => `${position} of ${total}`,
    divisionNames: {
      'Primera División': 'La Liga',
      'Segunda División': 'Segunda División',
      'Primera Federación': 'Primera Federación',
    },
  },
}