import '../models/placement_question.dart';

/// Perguntas do teste de nivelamento.
/// Bloco 1: assuntos do 1º terço das aulas. Bloco 2: do 2º terço.
/// Cada bloco tem 4 perguntas de escolha única, 1 de múltipla escolha
/// e 1 de resposta aberta.
const List<PlacementQuestion> placementQuestions = [
  // ======================= UX Design · 1º terço =======================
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
    block: 1,
    prompt: 'Qual profissional cuida dos textos da interface, como botões e mensagens de erro?',
    options: [
      'UX Researcher',
      'UI Designer',
      'Product Manager',
      'UX Writer',
    ],
    correctIndex: 3,
  ),
  PlacementQuestion.multiple(
    trailId: 'ux',
    block: 1,
    prompt: 'Quais destas atividades fazem parte do trabalho de UX? Marque todas que se aplicam.',
    options: [
      'Entender as necessidades dos usuários',
      'Configurar o servidor de banco de dados',
      'Testar se as pessoas conseguem usar o produto',
      'Definir o preço de venda do produto',
    ],
    correctIndexes: [0, 2],
  ),
  PlacementQuestion.open(
    trailId: 'ux',
    block: 1,
    prompt: 'Complete: UX é a sigla, em inglês, de "User ______".',
    acceptedAnswers: ['Experience', 'User Experience', 'Experiência'],
    placeholder: 'Digite a palavra que falta',
  ),

  // ======================= UX Design · 2º terço =======================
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
  PlacementQuestion(
    trailId: 'ux',
    block: 2,
    prompt: 'No Design Thinking, qual etapa vem logo depois de definir o problema?',
    options: [
      'Teste',
      'Lançamento',
      'Ideação',
      'Empatia',
    ],
    correctIndex: 2,
  ),
  PlacementQuestion.multiple(
    trailId: 'ux',
    block: 2,
    prompt: 'Quais destes são métodos de pesquisa qualitativa? Marque todos que se aplicam.',
    options: [
      'Entrevista em profundidade',
      'Teste de usabilidade moderado',
      'Questionário com milhares de respostas',
      'Análise de métricas de acesso',
    ],
    correctIndexes: [0, 1],
  ),
  PlacementQuestion.open(
    trailId: 'ux',
    block: 2,
    prompt: 'Quantas são as heurísticas de usabilidade de Jakob Nielsen? Responda com um número.',
    acceptedAnswers: ['10', 'dez'],
    placeholder: 'Digite o número',
  ),

  // ======================= Mobile Dev · 1º terço =======================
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
    block: 1,
    prompt: 'Qual comando roda o app Flutter no emulador ou no celular conectado?',
    options: ['flutter start', 'flutter build', 'flutter open', 'flutter run'],
    correctIndex: 3,
  ),
  PlacementQuestion.multiple(
    trailId: 'mobile',
    block: 1,
    prompt: 'Quais destes são widgets do Flutter? Marque todos que se aplicam.',
    options: ['Text', 'Activity', 'Column', 'ViewController'],
    correctIndexes: [0, 2],
  ),
  PlacementQuestion.open(
    trailId: 'mobile',
    block: 1,
    prompt: 'Complete a primeira linha da função principal de um app Dart:\n\n______ main() {',
    acceptedAnswers: ['void'],
    isCode: true,
    placeholder: 'Digite a palavra que falta',
  ),

  // ======================= Mobile Dev · 2º terço =======================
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
  PlacementQuestion(
    trailId: 'mobile',
    block: 2,
    prompt: 'Qual widget permite que a pessoa digite um texto, como um nome ou um e-mail?',
    options: ['TextField', 'Text', 'AppBar', 'Divider'],
    correctIndex: 0,
  ),
  PlacementQuestion.multiple(
    trailId: 'mobile',
    block: 2,
    prompt: 'Quais propriedades do BoxDecoration ajudam a estilizar um Container? Marque todas que se aplicam.',
    options: ['onPressed', 'gradient', 'itemCount', 'borderRadius'],
    correctIndexes: [1, 3],
  ),
  PlacementQuestion.open(
    trailId: 'mobile',
    block: 2,
    prompt: 'Complete o validador que mostra um erro quando o campo está vazio:\n\n'
        "if (value == null || value.______) return 'Campo obrigatório';",
    acceptedAnswers: ['isEmpty'],
    isCode: true,
    placeholder: 'Digite o que falta',
  ),

  // ======================= API REST · 1º terço =======================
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
    block: 1,
    prompt: 'Em REST, o que é um recurso?',
    options: [
      'O servidor onde a API roda',
      'A senha de acesso à API',
      'Uma informação exposta pela API e identificada por uma URI, como um usuário ou um pedido',
      'Um tipo de status code',
    ],
    correctIndex: 2,
  ),
  PlacementQuestion.multiple(
    trailId: 'api',
    block: 1,
    prompt: 'Quais destes elementos fazem parte de uma requisição HTTP? Marque todos que se aplicam.',
    options: [
      'O método, como GET ou POST',
      'Os cabeçalhos (headers)',
      'A tabela do banco de dados',
      'A URL do recurso',
    ],
    correctIndexes: [0, 1, 3],
  ),
  PlacementQuestion.open(
    trailId: 'api',
    block: 1,
    prompt: 'Qual é a sigla do protocolo usado para transferir dados na web e nas APIs REST?',
    acceptedAnswers: ['HTTP', 'HTTPS'],
    placeholder: 'Digite a sigla',
  ),

  // ======================= API REST · 2º terço =======================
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
  PlacementQuestion(
    trailId: 'api',
    block: 2,
    prompt: 'Qual método HTTP é usado para buscar dados, sem alterá-los?',
    options: ['POST', 'PUT', 'DELETE', 'GET'],
    correctIndex: 3,
  ),
  PlacementQuestion.multiple(
    trailId: 'api',
    block: 2,
    prompt: 'Quais destes status codes indicam sucesso? Marque todos que se aplicam.',
    options: [
      '200 OK',
      '404 Not Found',
      '201 Created',
      '500 Internal Server Error',
    ],
    correctIndexes: [0, 2],
  ),
  PlacementQuestion.open(
    trailId: 'api',
    block: 2,
    prompt: 'Qual status code indica que o recurso não foi encontrado? Responda com o número.',
    acceptedAnswers: ['404'],
    placeholder: 'Digite o número',
  ),

  // ======================= Game Dev · 1º terço =======================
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
    block: 1,
    prompt: 'Em C#, qual tipo de variável guarda um texto?',
    options: ['int', 'string', 'bool', 'float'],
    correctIndex: 1,
  ),
  PlacementQuestion.multiple(
    trailId: 'game',
    block: 1,
    prompt: 'Quais destes são operadores lógicos do C#? Marque todos que se aplicam.',
    options: ['&&', '++', '||', '=>'],
    correctIndexes: [0, 2],
  ),
  PlacementQuestion.open(
    trailId: 'game',
    block: 1,
    prompt: 'Complete a declaração de uma variável inteira chamada vidas, com o valor 3:\n\n'
        '______ vidas = 3;',
    acceptedAnswers: ['int'],
    isCode: true,
    placeholder: 'Digite o tipo',
  ),

  // ======================= Game Dev · 2º terço =======================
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
  PlacementQuestion(
    trailId: 'game',
    block: 2,
    prompt: 'Qual componente do Unity guarda a posição, a rotação e a escala de um objeto?',
    options: ['Rigidbody', 'Collider', 'AudioSource', 'Transform'],
    correctIndex: 3,
  ),
  PlacementQuestion.multiple(
    trailId: 'game',
    block: 2,
    prompt: 'Para um objeto 2D se mover com física e colidir com outros, quais componentes ele precisa? Marque todos que se aplicam.',
    options: ['Rigidbody2D', 'AudioSource', 'BoxCollider2D', 'Light'],
    correctIndexes: [0, 2],
  ),
  PlacementQuestion.open(
    trailId: 'game',
    block: 2,
    prompt: 'Complete o método que o Unity chama quando dois objetos 2D colidem:\n\n'
        'void ______(Collision2D collision)',
    acceptedAnswers: ['OnCollisionEnter2D'],
    isCode: true,
    placeholder: 'Digite o nome do método',
  ),
];