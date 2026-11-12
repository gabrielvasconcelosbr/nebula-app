import '../models/quiz_models.dart';

final List<QuizQuestion> quizQuestions = [
  QuizQuestion(
    question: "Qual dessas opções\nte representa melhor?",
    imagePath: 'assets/img/searching-illustration.png',
    imageScale: 1.05,
    options: const [
      QuizOption(
        label: "Sou Estudante/Universitário",
        weights: {ContentTrack.frontend: 1, ContentTrack.backend: 1},
      ),
      QuizOption(
        label: "Em transição de carreira",
        weights: {ContentTrack.gestao: 2},
      ),
      QuizOption(
        label: "Curioso sobre tecnologia",
        weights: {ContentTrack.uxui: 1, ContentTrack.softSkills: 1},
      ),
    ],
  ),
  QuizQuestion(
    question: "Qual teu objetivo\nprincipal no momento?",
    imagePath: 'assets/img/clock-illustration.png',
    imageScale: 0.85,
    options: const [
      QuizOption(
        label: "Conseguir um estágio",
        weights: {ContentTrack.frontend: 1, ContentTrack.backend: 1},
      ),
      QuizOption(
        label: "Aprender base sólida",
        weights: {ContentTrack.frontend: 1, ContentTrack.uxui: 1},
      ),
      QuizOption(
        label: "Migrar de área",
        weights: {ContentTrack.gestao: 2},
      ),
      QuizOption(
        label: "Manter constância",
        weights: {ContentTrack.softSkills: 2},
      ),
    ],
  ),
  QuizQuestion(
    question: "Quanto tempo tens\ndiariamente pra estudar?",
    imagePath: 'assets/img/home-illustration.png',
    isTimeQuestion: true,
    imageScale: 1.1,
    options: const [
      QuizOption(
        label: "30 minutos",
        weights: {ContentTrack.softSkills: 1},
        minutes: 30,
      ),
      QuizOption(
        label: "1 hora",
        weights: {ContentTrack.frontend: 1, ContentTrack.backend: 1},
        minutes: 60,
      ),
      QuizOption(
        label: "2 horas ou mais",
        weights: {ContentTrack.backend: 2, ContentTrack.uxui: 1},
        minutes: 120,
      ),
    ],
  ),
  QuizQuestion(
    question: "Qual área da tecnologia\nte interessa mais?",
    imagePath: 'assets/img/travel-illustration.png',
    imageScale: 1.01,
    options: const [
      QuizOption(
        label: "Front-End",
        weights: {ContentTrack.frontend: 3},
      ),
      QuizOption(
        label: "Back-End",
        weights: {ContentTrack.backend: 3},
      ),
      QuizOption(
        label: "UX/UI Design",
        weights: {ContentTrack.uxui: 3},
      ),
      QuizOption(
        label: "Gestão e Inovação",
        weights: {ContentTrack.gestao: 3},
      ),
    ],
  ),
  QuizQuestion(
    question: "Qual teu nível atual?",
    imagePath: 'assets/img/level-illustration.png',
    imageScale: 0.97,
    options: const [
      QuizOption(
        label: "Iniciante",
        weights: {ContentTrack.softSkills: 1},
      ),
      QuizOption(
        label: "Intermediário",
        weights: {ContentTrack.frontend: 1, ContentTrack.backend: 1},
      ),
      QuizOption(
        label: "Avançado",
        weights: {ContentTrack.backend: 2, ContentTrack.gestao: 1},
      ),
    ],
  ),
  QuizQuestion(
    question: "Como você se sente\nquando vai estudar?",
    imagePath: 'assets/img/mood-illustration.png',
    isMoodQuestion: true,
    imageScale: 0.98,
    options: const [
      QuizOption(label: "Motivado"),
      QuizOption(label: "Cansado"),
      QuizOption(label: "Curioso"),
      QuizOption(label: "Ansioso"),
    ],
  ),
];
