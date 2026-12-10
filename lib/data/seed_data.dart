import '../models/attendance.dart';
import '../models/breed.dart';
import '../models/competition.dart';
import '../models/competition_entry.dart';
import '../models/dog.dart';
import '../models/instructor.dart';
import '../models/lesson.dart';
import '../models/training_group.dart';
import '../models/user.dart';
import '../models/venue.dart';

final seedUsers = <User>[
  const User(
    id: 1,
    fullName: 'Анна Смирнова',
    email: 'anna@mail.ru',
    role: UserRole.owner,
  ),
  const User(
    id: 2,
    fullName: 'Игорь Волков',
    email: 'igor@mail.ru',
    role: UserRole.owner,
  ),
  const User(
    id: 3,
    fullName: 'Мария Кузнецова',
    email: 'maria@mail.ru',
    role: UserRole.owner,
  ),
  const User(
    id: 4,
    fullName: 'Павел Орлов',
    email: 'pavel@mail.ru',
    role: UserRole.owner,
  ),
  const User(
    id: 5,
    fullName: 'Елена Зайцева',
    email: 'elena@mail.ru',
    role: UserRole.owner,
  ),
  const User(
    id: 6,
    fullName: 'Никита Белов',
    email: 'nikita@mail.ru',
    role: UserRole.owner,
  ),
  const User(
    id: 7,
    fullName: 'Татьяна Лебедева',
    email: 'tatiana@mail.ru',
    role: UserRole.owner,
  ),
  const User(
    id: 8,
    fullName: 'Роман Козлов',
    email: 'roman@mail.ru',
    role: UserRole.owner,
  ),
  const User(
    id: 9,
    fullName: 'Сергей Петров',
    email: 'sergey@kennel.ru',
    role: UserRole.instructor,
  ),
  const User(
    id: 10,
    fullName: 'Ольга Иванова',
    email: 'olga@kennel.ru',
    role: UserRole.instructor,
  ),
  const User(
    id: 11,
    fullName: 'Дмитрий Соколов',
    email: 'admin@kennel.ru',
    role: UserRole.admin,
  ),
];

final seedBreeds = <Breed>[
  const Breed(id: 1, name: 'Немецкая овчарка', group: 'Пастушьи'),
  const Breed(id: 2, name: 'Бордер-колли', group: 'Пастушьи'),
  const Breed(id: 3, name: 'Лабрадор', group: 'Ретриверы'),
  const Breed(id: 4, name: 'Хаски', group: 'Северные'),
  const Breed(id: 5, name: 'Малинуа', group: 'Пастушьи'),
  const Breed(id: 6, name: 'Корги', group: 'Пастушьи'),
];

final seedDogs = <Dog>[
  Dog(
    id: 1,
    name: 'Рекс',
    breedId: 1,
    birthDate: DateTime(2020, 3, 12),
    ownerId: 1,
    notes: 'Послушный, любит апорт',
  ),
  Dog(
    id: 2,
    name: 'Белла',
    breedId: 2,
    birthDate: DateTime(2021, 7, 5),
    ownerId: 1,
    notes: 'Активная, нужен длинный выгул',
  ),
  Dog(
    id: 3,
    name: 'Макс',
    breedId: 3,
    birthDate: DateTime(2019, 11, 20),
    ownerId: 2,
  ),
  Dog(
    id: 4,
    name: 'Луна',
    breedId: 4,
    birthDate: DateTime(2022, 1, 15),
    ownerId: 2,
    notes: 'Плохо переносит жару',
  ),
  Dog(
    id: 5,
    name: 'Арчи',
    breedId: 5,
    birthDate: DateTime(2020, 9, 1),
    ownerId: 3,
  ),
  Dog(
    id: 6,
    name: 'Грета',
    breedId: 1,
    birthDate: DateTime(2018, 5, 30),
    ownerId: 3,
  ),
  Dog(
    id: 7,
    name: 'Тайсон',
    breedId: 2,
    birthDate: DateTime(2021, 2, 18),
    ownerId: 1,
  ),
  Dog(
    id: 8,
    name: 'Ника',
    breedId: 3,
    birthDate: DateTime(2023, 4, 10),
    ownerId: 2,
  ),
  Dog(
    id: 9,
    name: 'Джесси',
    breedId: 6,
    birthDate: DateTime(2022, 6, 21),
    ownerId: 4,
  ),
  Dog(
    id: 10,
    name: 'Барс',
    breedId: 1,
    birthDate: DateTime(2017, 8, 14),
    ownerId: 5,
  ),
  Dog(
    id: 11,
    name: 'Молли',
    breedId: 3,
    birthDate: DateTime(2023, 2, 2),
    ownerId: 6,
  ),
  Dog(
    id: 12,
    name: 'Оскар',
    breedId: 4,
    birthDate: DateTime(2019, 12, 9),
    ownerId: 7,
  ),
  Dog(
    id: 13,
    name: 'Симба',
    breedId: 5,
    birthDate: DateTime(2021, 10, 28),
    ownerId: 8,
  ),
  Dog(
    id: 14,
    name: 'Зара',
    breedId: 6,
    birthDate: DateTime(2020, 4, 4),
    ownerId: 4,
  ),
  Dog(
    id: 15,
    name: 'Феникс',
    breedId: 2,
    birthDate: DateTime(2018, 1, 19),
    ownerId: 5,
  ),
  Dog(
    id: 16,
    name: 'Дейзи',
    breedId: 3,
    birthDate: DateTime(2022, 9, 12),
    ownerId: 6,
  ),
  Dog(
    id: 17,
    name: 'Тор',
    breedId: 1,
    birthDate: DateTime(2021, 5, 7),
    ownerId: 7,
  ),
  Dog(
    id: 18,
    name: 'Ася',
    breedId: 5,
    birthDate: DateTime(2020, 11, 25),
    ownerId: 8,
  ),
  Dog(
    id: 19,
    name: 'Бублик',
    breedId: 6,
    birthDate: DateTime(2023, 7, 30),
    ownerId: 1,
  ),
  Dog(
    id: 20,
    name: 'Вольт',
    breedId: 2,
    birthDate: DateTime(2019, 3, 3),
    ownerId: 2,
  ),
  Dog(
    id: 21,
    name: 'Ева',
    breedId: 4,
    birthDate: DateTime(2022, 12, 1),
    ownerId: 3,
  ),
  Dog(
    id: 22,
    name: 'Кай',
    breedId: 1,
    birthDate: DateTime(2018, 10, 10),
    ownerId: 4,
  ),
];

final seedInstructors = <Instructor>[
  const Instructor(
    id: 1,
    userId: 9,
    specialization: 'ОКД и УГС',
    experienceYears: 8,
  ),
  const Instructor(
    id: 2,
    userId: 10,
    specialization: 'Аджилити',
    experienceYears: 5,
  ),
];

final seedVenues = <Venue>[
  const Venue(
    id: 1,
    name: 'Площадка «Северная»',
    address: 'ул. Лесная, 12',
    surface: 'Газон',
    capacity: 20,
  ),
  const Venue(
    id: 2,
    name: 'Площадка «Центральная»',
    address: 'пр. Мира, 45',
    surface: 'Песок',
    capacity: 30,
  ),
  const Venue(
    id: 3,
    name: 'Крытый манеж',
    address: 'ул. Спортивная, 3',
    surface: 'Резина',
    capacity: 15,
  ),
];

final seedGroups = <TrainingGroup>[
  const TrainingGroup(
    id: 1,
    name: 'ОКД — начинающие',
    instructorId: 1,
    venueId: 1,
    level: 'Начальный',
    maxDogs: 10,
  ),
  const TrainingGroup(
    id: 2,
    name: 'Аджилити — средние',
    instructorId: 2,
    venueId: 2,
    level: 'Средний',
    maxDogs: 8,
  ),
  const TrainingGroup(
    id: 3,
    name: 'ОКД — продвинутые',
    instructorId: 1,
    venueId: 3,
    level: 'Продвинутый',
    maxDogs: 12,
  ),
];

final seedLessons = <Lesson>[
  Lesson(
    id: 1,
    groupId: 1,
    scheduledAt: DateTime(2026, 12, 1, 18),
    topic: 'Команда «Рядом»',
    durationMinutes: 60,
  ),
  Lesson(
    id: 2,
    groupId: 1,
    scheduledAt: DateTime(2026, 12, 3, 18),
    topic: 'Выдержка',
    durationMinutes: 60,
  ),
  Lesson(
    id: 3,
    groupId: 2,
    scheduledAt: DateTime(2026, 12, 2, 19),
    topic: 'Слалом',
    durationMinutes: 90,
  ),
  Lesson(
    id: 4,
    groupId: 3,
    scheduledAt: DateTime(2026, 12, 4, 17),
    topic: 'Работа с запахом',
    durationMinutes: 60,
  ),
];

final seedAttendance = <Attendance>[
  const Attendance(
    id: 1,
    lessonId: 1,
    dogId: 1,
    status: AttendanceStatus.present,
  ),
  const Attendance(
    id: 2,
    lessonId: 1,
    dogId: 2,
    status: AttendanceStatus.present,
  ),
  const Attendance(id: 3, lessonId: 1, dogId: 7, status: AttendanceStatus.late),
  const Attendance(
    id: 4,
    lessonId: 3,
    dogId: 2,
    status: AttendanceStatus.present,
  ),
];

final seedCompetitions = <Competition>[
  Competition(
    id: 1,
    title: 'Осенний кубок ОКД',
    date: DateTime(2026, 12, 12),
    venueId: 2,
    discipline: 'ОКД',
  ),
  Competition(
    id: 2,
    title: 'Зимний аджилити-турнир',
    date: DateTime(2026, 12, 20),
    venueId: 1,
    discipline: 'Аджилити',
  ),
  Competition(
    id: 3,
    title: 'Кубок клуба по следовой работе',
    date: DateTime(2027, 1, 15),
    venueId: 3,
    discipline: 'Следовая работа',
  ),
];

final seedEntries = <CompetitionEntry>[
  const CompetitionEntry(
    id: 1,
    competitionId: 1,
    dogId: 1,
    status: EntryStatus.approved,
    score: 92.5,
    place: 2,
  ),
  const CompetitionEntry(
    id: 2,
    competitionId: 1,
    dogId: 5,
    status: EntryStatus.pending,
  ),
  const CompetitionEntry(
    id: 3,
    competitionId: 2,
    dogId: 2,
    status: EntryStatus.approved,
    score: 88.0,
    place: 3,
  ),
  const CompetitionEntry(
    id: 4,
    competitionId: 2,
    dogId: 7,
    status: EntryStatus.rejected,
  ),
];
