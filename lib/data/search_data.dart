class SearchTopic {
  final String label;
  final List<String> categories;

  const SearchTopic({required this.label, required this.categories});
}

const List<SearchTopic> searchTopics = [
  SearchTopic(
    label: 'UX/UI',
    categories: [
      'UX/UI Design',
      'Figma',
      'Adobe XD',
      'Motion Design',
      'Lightroom',
      'Adobe Illustrator',
    ],
  ),
  SearchTopic(
    label: 'Java',
    categories: [
      'Java básico',
      'Orientação a objetos',
      'Collections e streams',
      'Spring Boot',
      'Testes com JUnit',
      'Maven e Gradle',
    ],
  ),
  SearchTopic(
    label: 'C++',
    categories: [
      'Sintaxe e tipos',
      'Ponteiros e memória',
      'STL',
      'Orientação a objetos',
      'Algoritmos',
      'Jogos com C++',
    ],
  ),
  SearchTopic(
    label: 'Front-End',
    categories: [
      'HTML e CSS',
      'JavaScript',
      'React',
      'Acessibilidade',
      'Design responsivo',
      'Flutter',
    ],
  ),
  SearchTopic(
    label: 'FigmaJam',
    categories: [
      'Brainstorming',
      'Mapas mentais',
      'Fluxogramas',
      'Workshops',
      'Retrospectivas',
      'Modelos prontos',
    ],
  ),
  SearchTopic(
    label: 'Portfolio',
    categories: [
      'Estudos de caso',
      'Apresentação de projetos',
      'GitHub',
      'LinkedIn',
      'Currículo',
      'Entrevistas',
    ],
  ),
];