import 'package:flutter/material.dart';
import '../models/trail.dart';
import 'ux_course_data.dart';
import 'game_course_data.dart';
import 'mobile_course_data.dart';

List<Lesson> _lessons(String trailId, List<String> titles) {
  return [
    for (int i = 0; i < titles.length; i++)
      Lesson(id: '$trailId-${i + 1}', title: titles[i]),
  ];
}

final List<Trail> trails = [
  Trail(
    id: 'ux',
    title: 'UX Design',
    subtitle: 'Princípios, usabilidade e pesquisa',
    description:
        'A trilha de UX Design tem como objetivo orientar a pensar como designer: entender pessoas, diagnosticar problemas reais e transformar comportamentos em soluções funcionais.',
    instructor: 'David Arty',
    instructorAsset: 'assets/img/instructor-chief-of-design.png',
    duration: uxTotalDuration,
    imageAsset: 'assets/img/trail-ux.png',
    iconFractionW: 0.45,
    iconFractionH: 0.49,
    color: const Color(0xFFFFE3BC),
    iconColor: const Color(0xFFD99A4E),
    icon: Icons.palette,
    tags: const [
      'UX/UI',
      'Design',
      'Figma',
      'Adobe XD',
      'Usabilidade',
      'Pesquisa com usuários',
      'Prototipação',
      'Portfolio',
    ],
    lessons: uxLessons,
    playlistUrl: uxPlaylistUrl,
  ),
  Trail(
    id: 'mobile',
    title: 'Mobile Dev',
    subtitle: 'Desenvolva seu primeiro app',
    description:
        'A trilha de Mobile Dev introduz o estudante ao universo do desenvolvimento mobile. Em blocos curtos, o aluno aprende os fundamentos das interfaces móveis, lógica aplicada, navegação, estados, armazenamento local e integração com APIs.',
    instructor: 'Ricarth Lima',
    instructorAsset: 'assets/img/instructor-ricarth-lima.png',
    duration: mobileTotalDuration,
    imageAsset: 'assets/img/trail-mobile.png',
    iconFractionW: 0.48,
    iconFractionH: 0.50,
    color: const Color(0xFF636363),
    iconColor: const Color(0xFF2B2B2B),
    icon: Icons.psychology,
    tags: const [
      'Mobile',
      'Flutter',
      'Front-End',
      'Apps',
      'Interfaces',
      'Firebase',
    ],
    lessons: mobileLessons,
    playlistUrl: mobilePlaylistUrl,
    ),
  Trail(
    id: 'game',
    title: 'Game Dev',
    subtitle: 'Construa seu primeiro jogo',
    description:
        'A trilha de Game Dev introduz o desenvolvimento de jogos de forma leve, modular e acessível. Em blocos curtos e altamente práticos, o usuário aprende desde os fundamentos da lógica e mecânicas de jogo até a criação de pequenos projetos utilizando ferramentas reais do mercado.',
    instructor: 'Leandro Dotta',
    instructorAsset: 'assets/img/instructor-leandro-dotta.png',
    duration: gameTotalDuration,
    imageAsset: 'assets/img/trail-game-dev.png',
    iconFractionW: 0.53,
    iconFractionH: 0.38,
    color: const Color(0xFF697E91),
    iconColor: const Color(0xFF2F4358),
    icon: Icons.sports_esports,
    tags: const [
      'Game Dev',
      'Jogos',
      'C#',
      'Unity',
      'Lógica',
      'Mecânicas',
    ],
    lessons: gameLessons,
    playlistUrl: gamePlaylistUrl,),
  Trail(
    id: 'api',
    title: 'API REST',
    listTitleOverride: 'API Rest',
    subtitle: 'Construa sua primeira API',
    description:
        'A trilha de API REST mostra a lógica por trás da comunicação entre sistemas, mostrando como dados circulam, como serviços conversam entre si e como aplicações modernas se conectam ao mundo real. Em módulos curtos e orientados à prática, o estudante aprende a estruturar endpoints, lidar com requisições, organizar respostas e aplicar padrões fundamentais para construir APIs escaláveis e seguras.',
    instructor: 'Alissa Torres',
    instructorAsset: 'assets/img/instructor-alissa-torres.png',
    duration: '5h',
    imageAsset: 'assets/img/trail-api.png',
    iconFractionW: 0.46,
    iconFractionH: 0.53,
    color: const Color(0xFF7F9B6B),
    iconColor: const Color(0xFF3E5A32),
    icon: Icons.api,
    tags: const [
      'API',
      'REST',
      'HTTP',
      'Back-End',
      'Java',
      'Endpoints',
      'Segurança',
    ],
    lessons: _lessons('api', [
      'O que é uma API?',
      'REST: princípios e boas práticas',
      'HTTP na prática',
      'Endpoints e recursos',
      'Requisições e respostas',
      'Códigos de status',
      'Autenticação e segurança',
      'Versionamento e documentação',
      'Paginação e filtros',
      'Construindo sua primeira API',
    ]),
  ),
];
