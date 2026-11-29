import '../models/placement_question.dart';

/// Perguntas do teste de nivelamento.
/// Bloco 1: assuntos do 1º terço das aulas. Bloco 2: do 2º terço.
const List<PlacementQuestion> placementQuestions = [
  // ---------- UX Design ----------
  PlacementQuestion(
    trailId: 'ux',
    block: 1,
    prompt: 'Qual é o foco principal do UX Design?',
    options: [
      'A experiência completa da pessoa ao usar um produto',
      'Apenas as cores e a tipografia da interface',
      'A programação do back-end',
      'O plano de marketing do produto',
    ],
    correctIndex: 0,
  ),
  PlacementQuestion(
    trailId: 'ux',
    block: 1,
    prompt: 'Qual a diferença entre UX e UI?',
    options: [
      'São sinônimos e significam a mesma coisa',
      'UX cuida da experiência como um todo; UI, da interface visual',
      'UI cuida da pesquisa com usuários; UX, das cores',
      'UX vale só para apps; UI, só para sites',
    ],
    correctIndex: 1,
  ),
  PlacementQuestion(
    trailId: 'ux',
    block: 1,
    prompt: 'Quem costuma conduzir entrevistas e testes para entender as necessidades dos usuários?',
    options: [
      'UI Designer',
      'UX Writer',
      'UX Researcher',
      'Desenvolvedor back-end',
    ],
    correctIndex: 2,
  ),
  PlacementQuestion(
    trailId: 'ux',
    block: 2,
    prompt: 'Qual destas é uma das 10 heurísticas de usabilidade de Jakob Nielsen?',
    options: [
      'Usar o máximo de cores possível',
      'Esconder as opções avançadas de todos os usuários',
      'Priorizar animações longas',
      'Visibilidade do status do sistema',
    ],
    correctIndex: 3,
  ),
  PlacementQuestion(
    trailId: 'ux',
    block: 2,
    prompt: 'Qual a diferença entre pesquisa quantitativa e qualitativa?',
    options: [
      'A quantitativa mede números e frequências; a qualitativa busca entender motivos e comportamentos',
      'A qualitativa mede números; a quantitativa busca entender motivos',
      'A qualitativa usa apenas questionários online',
      'Não há diferença entre as duas',
    ],
    correctIndex: 0,
  ),
  PlacementQuestion(
    trailId: 'ux',
    block: 2,
    prompt: 'O que significam as letras da Matriz CSD?',
    options: [
      'Custos, Serviços e Demandas',
      'Certezas, Suposições e Dúvidas',
      'Clientes, Sistemas e Dados',
      'Conceito, Solução e Design',
    ],
    correctIndex: 1,
  ),

  // ---------- Mobile Dev ----------
  PlacementQuestion(
    trailId: 'mobile',
    block: 1,
    prompt: 'Em que linguagem são escritos os apps Flutter?',
    options: ['Kotlin', 'Dart', 'JavaScript', 'Swift'],
    correctIndex: 1,
  ),
  PlacementQuestion(
    trailId: 'mobile',
    block: 1,
    prompt: 'Qual comando cria um novo projeto Flutter pelo terminal?',
    options: [
      'flutter new nome_do_app',
      'dart init nome_do_app',
      'flutter create nome_do_app',
      'flutter start nome_do_app',
    ],
    correctIndex: 2,
  ),
  PlacementQuestion(
    trailId: 'mobile',
    block: 1,
    prompt: 'No Flutter, o que é um widget?',
    options: [
      'Uma peça da interface; as telas são montadas combinando widgets',
      'Um arquivo de configuração do Android',
      'Um banco de dados local do app',
      'Um plugin pago da loja de apps',
    ],
    correctIndex: 0,
  ),
  PlacementQuestion(
    trailId: 'mobile',
    block: 2,
    prompt: 'Para que serve uma classe de modelo (model) num app Flutter?',
    options: [
      'Definir as cores do tema do app',
      'Configurar o emulador Android',
      'Publicar o app na loja',
      'Representar os dados do app, como um produto ou um usuário',
    ],
    correctIndex: 3,
  ),
  PlacementQuestion(
    trailId: 'mobile',
    block: 2,
    prompt: 'Qual widget mostra uma barra no topo da tela, com o título?',
    options: ['TextField', 'AppBar', 'Image', 'Padding'],
    correctIndex: 1,
  ),
  PlacementQuestion(
    trailId: 'mobile',
    block: 2,
    prompt: 'Qual widget agrupa campos de formulário e permite validá-los juntos?',
    options: ['Column', 'Container', 'Form', 'AppBar'],
    correctIndex: 2,
  ),

  // ---------- API REST ----------
  PlacementQuestion(
    trailId: 'api',
    block: 1,
    prompt: 'O que é uma API?',
    options: [
      'Um tipo de banco de dados',
      'Um conjunto de regras que permite que sistemas diferentes se comuniquem',
      'Uma linguagem de programação',
      'Um servidor físico',
    ],
    correctIndex: 1,
  ),
  PlacementQuestion(
    trailId: 'api',
    block: 1,
    prompt: 'Qual protocolo é a base da comunicação nas APIs REST?',
    options: ['HTTP', 'FTP', 'SMTP', 'SSH'],
    correctIndex: 0,
  ),
  PlacementQuestion(
    trailId: 'api',
    block: 1,
    prompt: 'Qual formato de dados é o mais usado nas respostas de APIs REST?',
    options: ['MP3', 'PDF', 'EXE', 'JSON'],
    correctIndex: 3,
  ),
  PlacementQuestion(
    trailId: 'api',
    block: 2,
    prompt: 'Qual método HTTP é usado normalmente para criar um novo recurso?',
    options: ['GET', 'POST', 'DELETE', 'HEAD'],
    correctIndex: 1,
  ),
  PlacementQuestion(
    trailId: 'api',
    block: 2,
    prompt: 'O que indica um status code da família 4xx?',
    options: [
      'Que a requisição deu certo',
      'Um redirecionamento para outro endereço',
      'Um erro na requisição do cliente, como dados inválidos ou recurso inexistente',
      'Um erro interno do servidor',
    ],
    correctIndex: 2,
  ),
  PlacementQuestion(
    trailId: 'api',
    block: 2,
    prompt: 'Qual URI segue as boas práticas de nomenclatura REST?',
    options: [
      '/usuarios/42',
      '/getUsuario?id=42',
      '/usuarios/deletar/42',
      '/UsuarioController/buscar',
    ],
    correctIndex: 0,
  ),

  // ---------- Game Dev ----------
  PlacementQuestion(
    trailId: 'game',
    block: 1,
    prompt: 'Em que linguagem são escritos os scripts do Unity?',
    options: ['Python', 'Dart', 'C#', 'Lua'],
    correctIndex: 2,
  ),
  PlacementQuestion(
    trailId: 'game',
    block: 1,
    prompt: 'Em C#, qual estrutura repete um bloco de código enquanto uma condição for verdadeira?',
    options: ['while', 'if', 'switch', 'class'],
    correctIndex: 0,
  ),
  PlacementQuestion(
    trailId: 'game',
    block: 1,
    prompt: 'Em C#, o que é uma classe?',
    options: [
      'Uma variável que guarda texto',
      'Um arquivo de imagem do jogo',
      'Uma cena do Unity',
      'Um molde que define os dados e os comportamentos de um tipo de objeto',
    ],
    correctIndex: 3,
  ),
  PlacementQuestion(
    trailId: 'game',
    block: 2,
    prompt: 'No Unity, o que é um GameObject?',
    options: [
      'Um objeto da cena que ganha comportamentos pelos componentes adicionados a ele',
      'Um script em C#',
      'O arquivo final do jogo exportado',
      'A janela principal do editor',
    ],
    correctIndex: 0,
  ),
  PlacementQuestion(
    trailId: 'game',
    block: 2,
    prompt: 'Em um script MonoBehaviour, qual método é chamado a cada quadro (frame) do jogo?',
    options: ['Start', 'Update', 'Awake', 'OnDestroy'],
    correctIndex: 1,
  ),
  PlacementQuestion(
    trailId: 'game',
    block: 2,
    prompt: 'Para que serve um Prefab no Unity?',
    options: [
      'Configurar o áudio do jogo',
      'Exportar o jogo para Windows',
      'Guardar um GameObject pronto para ser reutilizado, como um inimigo',
      'Escrever comentários no código',
    ],
    correctIndex: 2,
  ),
];