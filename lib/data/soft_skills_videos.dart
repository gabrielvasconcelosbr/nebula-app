import '../models/soft_skill.dart';

class SoftSkillVideo {
  final String videoId;
  final String videoTitle;
  final String author;
  final int seconds;

  const SoftSkillVideo({
    required this.videoId,
    required this.videoTitle,
    required this.author,
    required this.seconds,
  });
}

const Map<String, SoftSkillVideo> softSkillVideos = {
  'linkedin-1': SoftSkillVideo(
    videoId: 'GDEBYv4TrUg',
    videoTitle: 'Como CRIAR seu PERFIL e começar no LINKEDIN do jeito certo (2026)',
    author: 'Linkedin é pra mim?',
    seconds: 620,
  ),
  'linkedin-2': SoftSkillVideo(
    videoId: 'oZlALGWz2io',
    videoTitle: 'Como Usar Habilidades no LinkedIn para SER ENCONTRADO (Quase Ninguém Faz Isso)',
    author: 'Alex Silva Consultoria',
    seconds: 483,
  ),
  'linkedin-3': SoftSkillVideo(
    videoId: 'DO7afP2zd2U',
    videoTitle: 'Faça projetos reais para seu portfolio | OS 5 MELHORES',
    author: 'Primata Hub',
    seconds: 470,
  ),
  'linkedin-4': SoftSkillVideo(
    videoId: 'fiqTP3dKgH8',
    videoTitle: 'Dicas para Tornar Seu Portfólio no GitHub Irresistível',
    author: 'Celso Kitamura | Mentor de Programadores',
    seconds: 335,
  ),
  'linkedin-5': SoftSkillVideo(
    videoId: 'qxAD9It_peg',
    videoTitle: 'Como Criar conteúdo no LinkedIn que gera Conexões!',
    author: 'Carol Moya',
    seconds: 240,
  ),
  'carreira-1': SoftSkillVideo(
    videoId: 'vkFNqsrjY2E',
    videoTitle: 'CARREIRAS EM TI: 10 MELHORES opções pra VOCÊ!',
    author: 'Dev Robert',
    seconds: 653,
  ),
  'carreira-2': SoftSkillVideo(
    videoId: 'LhLTk8KFcyE',
    videoTitle: 'Como desenvolver autoconhecimento?',
    author: 'Gabriela Affonso',
    seconds: 593,
  ),
  'carreira-3': SoftSkillVideo(
    videoId: 'EPyL87qLh60',
    videoTitle: 'COMO CONSEGUIR estágio em TI 2026? O QUE NÃO TE FALAM!',
    author: 'Daniel Carneiro | Carreira DEV & Mercado de TI',
    seconds: 573,
  ),
  'carreira-4': SoftSkillVideo(
    videoId: 'KxJAakE4ge0',
    videoTitle: 'Como Migrar para a Área de TI em 2026 Começando do Zero',
    author: 'Refatorando',
    seconds: 1041,
  ),
  'carreira-5': SoftSkillVideo(
    videoId: 'TN0SM41OyUA',
    videoTitle: 'Plano de desenvolvimento individual (PDI) - Veja como fazer para acelerar sua carreira - Laura Widal',
    author: 'Laura Widal',
    seconds: 562,
  ),
  'networking-1': SoftSkillVideo(
    videoId: 'gCoH6I5TAKc',
    videoTitle: '85% das VAGAS DE EMPREGO são por INDICAÇÃO: por que devs precisam investir em NETWORKING',
    author: 'Alura',
    seconds: 396,
  ),
  'networking-2': SoftSkillVideo(
    videoId: 'GKTgVifsb1o',
    videoTitle: 'Crie o Seu Pitch e Apresente-se Melhor Nas Entrevistas Com Apenas 3 MINUTOS!',
    author: 'Diego Cidade - Academia do Universitário',
    seconds: 502,
  ),
  'networking-3': SoftSkillVideo(
    videoId: 'ngYUPCEZQzc',
    videoTitle: 'COMO FAZER NETWORKING EM EVENTOS?',
    author: 'ROI Hunters',
    seconds: 245,
  ),
  'networking-4': SoftSkillVideo(
    videoId: 'SaP2SYc5w68',
    videoTitle: 'Como Mandar Mensagem para Recrutador no LinkedIn',
    author: 'Alex Silva Consultoria',
    seconds: 560,
  ),
  'networking-5': SoftSkillVideo(
    videoId: 'KqHKnHc64ww',
    videoTitle: 'NETWORKING: Dicas simples de como fazer e manter a sua rede de contatos profissional',
    author: 'Na Prática',
    seconds: 332,
  ),
  'comunicacao-1': SoftSkillVideo(
    videoId: 'SglqczaEPHk',
    videoTitle: 'Como ESCREVER Bem? Veja as 7 Dicas INFALÍVEIS Para Escrever Bem!',
    author: 'Português sem Enrolação - Professora Lis',
    seconds: 581,
  ),
  'comunicacao-2': SoftSkillVideo(
    videoId: 'HtxpxajekJc',
    videoTitle: 'COMO ESCREVER E-MAILS PROFISSIONAIS (Passo a Passo Prático)',
    author: 'Blog Abri Minha Empresa',
    seconds: 605,
  ),
  'comunicacao-3': SoftSkillVideo(
    videoId: 'Z30r06x0ieQ',
    videoTitle: 'Como se posicionar em reuniões?',
    author: 'ÓHQUEMFALA! Comunicação e Oratória',
    seconds: 567,
  ),
  'comunicacao-4': SoftSkillVideo(
    videoId: 'T58FNrUtQxM',
    videoTitle: 'Como deixar suas APRESENTAÇÕES CORPORATIVAS mais PROFISSIONAIS',
    author: 'Tudo Sem Firulas | MINIMIZA',
    seconds: 436,
  ),
  'comunicacao-5': SoftSkillVideo(
    videoId: '9GiafcoDf6E',
    videoTitle: 'O PODER DO FEEDBACK | Série “Profissional do Futuro”',
    author: 'Prazer, Karnal - Canal Oficial de Leandro Karnal',
    seconds: 610,
  ),
  'comunicacao-6': SoftSkillVideo(
    videoId: 'LS1sACcIyO8',
    videoTitle: '3 técnicas para usar sua voz com mais autoridade',
    author: 'ÓHQUEMFALA! Comunicação e Oratória',
    seconds: 556,
  ),
};

SoftSkillModule _withVideo(SoftSkillModule module) {
  final video = softSkillVideos[module.id];

  if (video == null) return module;

  return SoftSkillModule(
    id: module.id,
    title: module.title,
    seconds: video.seconds,
    videoId: video.videoId,
    videoTitle: video.videoTitle,
    author: video.author,
  );
}

List<SoftSkill> withSoftSkillVideos(List<SoftSkill> items) {
  return [
    for (final item in items)
      SoftSkill(
        id: item.id,
        title: item.title,
        description: item.description,
        cardAsset: item.cardAsset,
        thumbnailAsset: item.thumbnailAsset,
        icon: item.icon,
        featured: item.featured,
        modules: [for (final module in item.modules) _withVideo(module)],
      ),
  ];
}
