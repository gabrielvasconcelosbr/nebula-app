import 'package:flutter/material.dart';
import '../models/soft_skill.dart';
import 'soft_skills_videos.dart';

final List<SoftSkill> softSkills = withSoftSkillVideos(const [
  SoftSkill(
    id: 'linkedin-portfolio',
    title: 'LinkedIn e Portfólio',
    description:
        'Aprenda a montar um perfil profissional e um portfólio que apresentem seus projetos com clareza e despertem o interesse de quem recruta.',
    cardAsset: 'assets/img/soft-skills-linkedin.png',
    icon: Icons.work_outline,
    featured: true,
    modules: [
      SoftSkillModule(id: 'linkedin-1', title: 'Foto, título e resumo', seconds: 215),
      SoftSkillModule(id: 'linkedin-2', title: 'Experiências e habilidades', seconds: 260),
      SoftSkillModule(id: 'linkedin-3', title: 'Escolhendo projetos para o portfólio', seconds: 300),
      SoftSkillModule(id: 'linkedin-4', title: 'Contando a história de cada projeto', seconds: 285),
      SoftSkillModule(id: 'linkedin-5', title: 'Publicando e ganhando visibilidade', seconds: 240),
    ],
  ),
  SoftSkill(
    id: 'rota-carreira',
    title: 'Carreira',
    description:
        'Descubra caminhos possíveis na área de tecnologia e monte um plano de estudos realista, do primeiro estágio ao primeiro emprego.',
    cardAsset: 'assets/img/soft-skills-carreira.png',
    icon: Icons.alt_route,
    featured: true,
    modules: [
      SoftSkillModule(id: 'carreira-1', title: 'Áreas e funções em tecnologia', seconds: 270),
      SoftSkillModule(id: 'carreira-2', title: 'Autoconhecimento e interesses', seconds: 230),
      SoftSkillModule(id: 'carreira-3', title: 'Do estágio ao primeiro emprego', seconds: 300),
      SoftSkillModule(id: 'carreira-4', title: 'Montando seu plano de seis meses', seconds: 280),
      SoftSkillModule(id: 'carreira-5', title: 'Acompanhando sua evolução', seconds: 210),
    ],
  ),
  SoftSkill(
    id: 'networking',
    title: 'Networking',
    description:
        'Aprenda a criar e manter conexões profissionais de forma natural, dentro e fora das redes sociais.',
    cardAsset: 'assets/img/soft-skills-networking.png',
    icon: Icons.groups_outlined,
    featured: true,
    modules: [
      SoftSkillModule(id: 'networking-1', title: 'O que é networking de verdade', seconds: 220),
      SoftSkillModule(id: 'networking-2', title: 'Como se apresentar', seconds: 245),
      SoftSkillModule(id: 'networking-3', title: 'Conversando em eventos', seconds: 290),
      SoftSkillModule(id: 'networking-4', title: 'Abordando pessoas online', seconds: 260),
      SoftSkillModule(id: 'networking-5', title: 'Mantendo contatos ao longo do tempo', seconds: 235),
    ],
  ),
  SoftSkill(
    id: 'comunicacao-corporativa',
    title: 'Comunicação Corporativa',
    description:
        'A trilha de Comunicação Corporativa foi desenvolvida para capacitar o usuário a se expressar com clareza, profissionalismo e impacto nos ambientes de trabalho. Em módulos curtos, o conteúdo aborda desde a escrita de e-mails e mensagens até apresentações, reuniões e feedback, sempre com exemplos do dia a dia profissional.',
    cardAsset: 'assets/img/mood-illustration.png',
    thumbnailAsset: 'assets/img/softskill-comunicacao-corporativa.png',
    icon: Icons.forum_outlined,
    modules: [
      SoftSkillModule(id: 'comunicacao-1', title: 'Clareza na escrita', seconds: 250),
      SoftSkillModule(id: 'comunicacao-2', title: 'E-mails e mensagens profissionais', seconds: 320),
      SoftSkillModule(id: 'comunicacao-3', title: 'Comunicação em reuniões', seconds: 280),
      SoftSkillModule(id: 'comunicacao-4', title: 'Apresentações com impacto', seconds: 315),
      SoftSkillModule(id: 'comunicacao-5', title: 'Dar e receber feedback', seconds: 230),
      SoftSkillModule(id: 'comunicacao-6', title: 'Postura e tom de voz', seconds: 220),
    ],
  ),
]);

List<SoftSkill> featuredSoftSkills({bool Function(SoftSkill item)? where}) {
  final featured = softSkills.where((item) => item.featured);

  return (where == null ? featured : featured.where(where)).toList();
}