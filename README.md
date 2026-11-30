<p align="center">
  <img src="docs/assets/nebula-banner.svg" alt="Nebula: estude no ritmo do seu tempo" width="100%">
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.47-99A6FF?style=for-the-badge&logo=flutter&logoColor=99A6FF&labelColor=1B1B1B">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3-99A6FF?style=for-the-badge&logo=dart&logoColor=99A6FF&labelColor=1B1B1B">
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-AI%20Logic-5A6BD6?style=for-the-badge&logo=firebase&logoColor=F79334&labelColor=1B1B1B">
  <img alt="Gemini" src="https://img.shields.io/badge/Gemini-IA-5A6BD6?style=for-the-badge&logo=googlegemini&logoColor=99A6FF&labelColor=1B1B1B">
  <img alt="Android" src="https://img.shields.io/badge/Android-app-323C77?style=for-the-badge&logo=android&logoColor=99A6FF&labelColor=1B1B1B">
</p>

<p align="center">
  <b>Aplicativo de streaming educacional com inteligência adaptativa</b><br>
  que se ajusta ao tempo de estudo, ao humor e às áreas de interesse de cada pessoa.
</p>

<p align="center">
  <a href="#-documentação">Documentação</a> ·
  <a href="#-funcionalidades">Funcionalidades</a> ·
  <a href="#-análise-de-currículo-com-ia">Análise de currículo</a> ·
  <a href="#-ponto-de-partida-e-nivelamento">Nivelamento</a> ·
  <a href="#-começando">Começando</a> ·
  <a href="#-testes">Testes</a> ·
  <a href="#-como-contribuir">Como contribuir</a>
</p>

---

## 📚 Documentação

> [!IMPORTANT]
> A documentação completa do projeto, com o passo a passo de tudo o que foi construído, a configuração do Firebase, as decisões sobre a IA e a solução de problemas, está aqui:
>
> **[📖 Abrir a documentação do Nebula](https://claude.ai/artifact/Kfq1ZvXk1Ky8JSiDpjNZxZ)**
>
> 🗓️ **Última atualização da documentação:** 27/11/2026 · **README atualizado em:** 30/11/2026

---

## 🪐 Sobre o Nebula

O Nebula é um app de estudos em tecnologia que **monta a trilha de cada pessoa a partir de quem ela já é**. Em vez de todo mundo começar do zero, o app lê o currículo do usuário, identifica as habilidades e o nível dele, recomenda trilhas de estudo e **começa cada trilha no ponto certo**, pulando as aulas que a pessoa já domina.

Em qualquer curso, a pessoa também pode descobrir por onde começar com um **teste de nivelamento** de 12 perguntas.

Quem preferir não enviar o currículo responde a um **quiz rápido** sobre perfil, área de interesse, nível, tempo disponível, objetivo e humor ao estudar.

---

## ✨ Funcionalidades

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>🧭 Onboarding inteligente</h3>
      Análise do currículo em PDF com IA ou quiz de perfil, revisão das habilidades encontradas e recomendação de trilhas com o nível sugerido.
    </td>
    <td width="50%" valign="top">
      <h3>🗺️ Trilhas de estudo</h3>
      Quatro cursos em vídeo: <b>UX Design</b> (30 aulas), <b>Mobile Dev com Flutter</b> (25), <b>Game Dev com Unity</b> (71) e <b>API REST</b> (10), com player próprio e progresso salvo por usuário.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>⏱️ Blocos diários</h3>
      Plano de estudo do dia em blocos curtos, com exercícios e resumo ao final de cada bloco.
    </td>
    <td width="50%" valign="top">
      <h3>💬 Soft skills</h3>
      Conteúdos sobre carreira, LinkedIn e networking para desenvolver habilidades comportamentais.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🚀 Começar no ponto certo</h3>
      Depois da análise, o botão "Começar pela aula X" abre a trilha escolhida já no ponto indicado para o nível da pessoa.
    </td>
    <td width="50%" valign="top">
      <h3>🎯 Nivelamento por curso</h3>
      Em qualquer curso não iniciado, a pessoa descobre por onde começar pelo currículo ou por um teste de 12 perguntas.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🏆 Conquistas e XP</h3>
      Níveis de experiência, sequência de dias estudados e conquistas para manter o ritmo.
    </td>
    <td width="50%" valign="top">
      <h3>📝 Anotações e busca</h3>
      Editor de anotações pessoais e busca no catálogo de conteúdos.
    </td>
  </tr>
</table>

---

## 🤖 Análise de currículo com IA

A análise usa o **Gemini**, do Google, através do **Firebase AI Logic**, no plano gratuito do Firebase. A regra principal do projeto é: **o currículo só sai do celular depois de anonimizado.**

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#323C77','primaryTextColor':'#E9E9E9','primaryBorderColor':'#99A6FF','lineColor':'#99A6FF','fontFamily':'Poppins, sans-serif','clusterBkg':'#1F212E','clusterBorder':'#5A6BD6','edgeLabelBackground':'#1B1B1B'}}}%%
flowchart TD
    subgraph celular["📱 No celular: nada pessoal sai daqui"]
        A["📄 PDF do currículo"] --> B["🔎 Extração do texto<br/>pdfrx"]
        B --> C["🔒 Anonimização<br/>nome, e-mail, telefone, CPF, links"]
    end
    subgraph firebase["☁️ Firebase · plano Spark"]
        D["🛡️ App Check"] --> E["✨ Firebase AI Logic"]
        E --> F["🤖 Gemini<br/>habilidades e experiências"]
    end
    C -->|texto anônimo| D
    F -->|JSON| G["✅ Conferente<br/>regras do app e nível calculado"]
    G --> H["🧭 Revisão de habilidades"]
    H --> I["🗺️ Trilhas recomendadas"]
```

**Como as responsabilidades estão divididas:**

| Etapa | Quem faz | Por quê |
| --- | --- | --- |
| Ler o PDF | O celular (`pdfrx`) | Nenhum dado sai do aparelho antes da anonimização |
| Remover dados pessoais | O celular (`ResumeAnonymizer`) | Privacidade e LGPD |
| Entender habilidades e experiências | O Gemini | É onde a IA é forte: interpretar texto |
| Calcular o nível e aplicar limites | O código (`ResumeAiParser`) | Contas e regras precisam dar sempre o mesmo resultado |
| Corrigir o que a IA errou | O usuário, na tela de revisão | Quem melhor conhece a própria trajetória |

> [!NOTE]
> **O prompt orienta, o código garante.** Tudo o que pode quebrar uma tela (destaques demais, habilidades repetidas, resposta fora do formato) tem uma proteção no código, mesmo que a IA não cumpra a instrução à risca.

---

## 🎯 Ponto de partida e nivelamento

O Nebula divide cada curso em **terços** e usa o nível da pessoa para decidir onde ela começa:

| Nível | Começa em | Exemplo (UX Design, 30 aulas) |
| --- | --- | --- |
| Iniciante | Aula 1 | Aula 1 |
| Intermediário | Pula o 1º terço | Aula 11 |
| Avançado | Pula os dois primeiros terços | Aula 21 |

As aulas puladas são marcadas como concluídas, e a pessoa pode desmarcar qualquer uma. O nível pode vir de dois lugares:

**Pelo currículo.** O nível geral vem do tempo de experiência prática, mas tem um **teto por curso**: a habilidade mais forte relacionada àquele curso. Alguém com estágio em outra área, sem nenhuma habilidade de jogos, começa o Game Dev na aula 1. A regra fica em `lib/services/trail_start.dart`.

**Pelo teste de nivelamento.** São 12 perguntas por curso, 6 sobre cada um dos dois primeiros terços:

| Tipo | Por terço | Como é corrigida |
| --- | --- | --- |
| Escolha única | 4 | Pela opção marcada |
| Múltipla escolha | 1 | Só conta se marcar exatamente as opções certas |
| Resposta aberta | 1 | Comparada com as respostas aceitas, ignorando maiúsculas, acentos e espaços; em código, todos os espaços e o ponto e vírgula |

Para pular um terço, a pessoa pode errar **no máximo uma** pergunta dele, e os terços são avaliados em ordem. Todas as perguntas têm a opção "Não sei", que conta como erro. As perguntas ficam em `lib/data/placement_questions_data.dart`.

> [!NOTE]
> As respostas abertas são corrigidas pelo próprio app, sem IA: o resultado é instantâneo, funciona sem internet e é sempre o mesmo para a mesma resposta. Se houver outra forma comum de escrever uma resposta certa, inclua-a em `acceptedAnswers`.

---

## 🧰 Tecnologias

| Categoria | Ferramentas |
| --- | --- |
| App | Flutter, Dart, Google Fonts (Unbounded e Poppins) |
| Autenticação | Firebase Authentication |
| Inteligência artificial | Firebase AI Logic, Gemini Developer API |
| Segurança | Firebase App Check (provedor de depuração no desenvolvimento, Play Integrity na publicação) |
| Leitura de PDF | pdfrx (PDFium) |
| Armazenamento local | shared_preferences, flutter_secure_storage |
| Arquivos e imagens | file_picker, image_picker, path_provider |
| Vídeos e links | youtube_player_iframe, url_launcher |
| Qualidade | flutter_test, flutter_lints |

---

## 🚀 Começando

### Pré-requisitos

- **Flutter 3.47** ou superior (`flutter --version`)
- **Android Studio** com o Android SDK e um celular Android com a **depuração USB** ativada
- **Windows:** o **Modo de Desenvolvedor** ativado (`start ms-settings:developers`), necessário para compilar projetos com plugins
- **Para rodar os testes no Windows:** o **Visual Studio** com a carga de trabalho **"Desenvolvimento para desktop com C++"**
- **Acesso ao projeto Firebase** `nebula-f675b`: peça ao proprietário do projeto para adicionar o seu e-mail como **Editor**

### Instalação

```powershell
git clone https://github.com/gabrielvasconcelosbr/nebula-app.git
cd nebula-app
flutter pub get
flutter run
```

### Liberando a IA no seu aparelho (App Check)

A análise de currículo só funciona em aparelhos autorizados. Na primeira vez em cada celular:

1. Rode o app com `flutter run`.
2. No terminal, procure a linha com `DebugAppCheckProvider` e copie o código no final dela (o *token de depuração*).
3. No console do Firebase, vá em **Segurança › App Check › Apps**, abra o menu **⋮** do app e escolha **Gerenciar tokens de depuração**.
4. Cadastre o token com um nome que identifique o aparelho e aguarde de 2 a 3 minutos.

> [!WARNING]
> O token pertence à **instalação do app**. Desinstalar o app, limpar os dados ou trocar de celular gera um token novo, que também precisa ser cadastrado. **Nunca** coloque o token no código nem o compartilhe em grupos ou issues.

> [!TIP]
> **Atalhos de desenvolvimento** em `lib/services/start_flow.dart` (só funcionam em modo debug):
> - `debugForceResumeFlow = true` abre o app direto na tela de upload do currículo.
> - `debugResetTrailProgress = true`, junto com o anterior, zera o progresso das trilhas da conta logada.
>
> Aperte `R` no terminal para aplicar. **Volte os dois para `false` antes de fazer commit.**

---

## 🧪 Testes

```powershell
flutter test
```

Os testes rodam no próprio computador, sem precisar do celular. Alguns dos principais:

| Arquivo | O que garante |
| --- | --- |
| `resume_anonymizer_test.dart` | Dados pessoais saem do texto e as informações profissionais ficam |
| `resume_ai_parser_test.dart` | A resposta da IA respeita as regras do app |
| `experience_level_test.dart` | O nível é calculado corretamente pelos períodos de experiência |
| `analysis_failure_test.dart` | Cada tipo de erro mostra a mensagem certa ao usuário |
| `trail_start_test.dart` | O ponto de partida respeita o nível e o teto pelas habilidades |
| `placement_test_test.dart` | O banco de perguntas está completo e cada tipo de resposta é corrigido certo |
| `trail_progress_store_test.dart` | O progresso das trilhas, incluindo as aulas puladas |

---

## 🗂️ Estrutura do projeto

```text
lib/
├── data/        # Catálogo fixo: trilhas, aulas, quiz, soft skills e exercícios
├── models/      # Modelos de dados: perfil do currículo, trilhas, conquistas, notas
├── screens/     # Telas do app
├── services/    # Regras de negócio: análise com IA, anonimização, progresso, login
├── widgets/     # Componentes visuais reutilizáveis
├── styles.dart  # Paleta de cores do app
└── main.dart    # Inicialização: Firebase, App Check, pdfrx e serviço de análise
test/            # Testes automatizados
docs/assets/     # Imagens usadas neste README
```

---

## 🛣️ Status do desenvolvimento

- [x] Extração do texto do PDF no próprio celular
- [x] Anonimização dos dados pessoais antes do envio
- [x] Análise com Gemini protegida pelo App Check
- [x] Nível calculado pelo tempo de experiência
- [x] Mensagens de erro específicas para cada falha
- [x] Aula inicial de cada trilha de acordo com o nível
- [x] Botão "Começar pela aula X" na tela de trilhas recomendadas
- [x] Nivelamento por curso, pelo currículo ou por teste de 12 perguntas
- [ ] Revisão das perguntas do nivelamento por quem conhece cada assunto
- [ ] Repaginação da tela de trilhas recomendadas *(proposta em aprovação)*

---

## 🤝 Como contribuir

1. **Crie uma branch** a partir da `master`: `git checkout -b feature/nome-da-funcionalidade`
2. **Antes de cada commit**, rode `git status` e `flutter test`
3. **Use prefixos nas mensagens de commit:**

| Prefixo | Quando usar |
| --- | --- |
| `feat:` | Nova funcionalidade |
| `fix:` | Correção de erro |
| `chore:` | Manutenção, configuração, arquivos gerados |
| `docs:` | Documentação |

> [!CAUTION]
> Use `git add .` só quando **tudo** o que aparece no `git status` deve ir para o repositório. Se houver código de teste temporário no meio, adicione arquivo por arquivo.

---

<p align="center">
  <img src="assets/img/nebula-icon.png" alt="" width="40"><br>
  <sub>Feito com 💜 pela equipe Nebula · Estude no ritmo do seu tempo</sub>
</p>