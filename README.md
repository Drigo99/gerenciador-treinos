# Gerenciador de Treinos

## 1. Nome do projeto
**Gerenciador de Treinos** — Aplicativo mobile para organização de fichas de treino e acompanhamento de progressão de cargas.

## 2. Problema, público-alvo e objetivo
* **Problema:** Praticantes de musculação frequentemente anotam seus treinos em blocos de notas genéricos ou planilhas pouco práticas para uso durante a academia, dificultando o acompanhamento das séries executadas e a visualização da progressão de carga ao longo das semanas.
* **Público-alvo:** Praticantes de musculação e atividades físicas que desejam organizar suas rotinas de treino por grupo muscular e monitorar sua evolução de força.
* **Objetivo:** Fornecer uma aplicação mobile simples, rápida e offline para cadastrar fichas de treino, registrar a execução dos exercícios na academia, atualizar pesos e visualizar gráficos de evolução de carga.

## 3. Nomes dos integrantes
* Rodrigo Seibel Sander

## 4. Funcionalidades implementadas
* **CRUD Completo de Treinos:** Cadastro, listagem, edição e exclusão de fichas de treino com múltiplos exercícios (nome, séries, repetições e carga em kg).
* **Pesquisa e Filtragem:** Busca dinâmica por nome do treino e filtragem por grupo muscular principal (`Todos`, `Peito`, `Costas`, `Pernas`, `Ombros`, `Braços`, `Full Body`).
* **Execução de Treino Interativa:** Marcação de exercícios concluídos durante a sessão, atualização rápida de carga em tempo real e opção para reiniciar as marcações para um novo dia de treino.
* **Validação de Formulários:** Verificação de campos obrigatórios, tamanho mínimo de texto e valores numéricos positivos antes de salvar registros.
* **Gráfico de Evolução de Cargas:** Visualização em gráfico de linha do histórico de pesos registrados para cada exercício.

## 5. Tecnologias e pacotes utilizados
* **Linguagem:** Dart
* **Framework:** Flutter (Material Design 3)
* **Pacotes externos:**
  * [`shared_preferences`](https://pub.dev/packages/shared_preferences): Persistência local dos dados em formato JSON.
  * [`fl_chart`](https://pub.dev/packages/fl_chart): Renderização dos gráficos interativos de linha para evolução de cargas.

## 6. Estrutura do projeto
```text
lib/
  main.dart                             # Ponto de entrada e configuração de tema
  models/
    exercicio.dart                      # Modelo de Exercício e RegistroCarga (serialização JSON)
    treino.dart                         # Modelo de Treino e cálculo de progresso
  services/
    treino_service.dart                 # Camada de acesso a dados (CRUD com shared_preferences)
  screens/
    home_screen.dart                    # Tela principal com listagem, busca e filtros
    treino_form_screen.dart             # Formulário de cadastro e edição de treinos
    treino_execucao_screen.dart         # Tela de execução do treino e atualização de cargas
    evolucao_grafico_screen.dart        # Tela do recurso adicional (gráfico de evolução)
  widgets/
    treino_card.dart                    # Widget reutilizável para exibição de cada treino na lista
    exercicio_tile.dart                 # Widget reutilizável para interação com cada exercício
```

## 7. Versão do Flutter, plataforma e instruções de execução
* **Versão do Flutter:** Flutter 3.x / Dart 3.x
* **Plataforma alvo:** Flutter Web (testado em largura mobile) e Android

### Como executar o projeto localmente:
1. Clone este repositório:
   ```bash
   git clone https://github.com/Drigo99/gerenciador-treinos.git
   ```
2. Acesse a pasta do projeto:
   ```bash
   cd gerenciador-treinos
   ```
3. Instale as dependências:
   ```bash
   flutter pub get
   ```
4. Execute a aplicação (no navegador Chrome com porta fixa para manter a persistência local, ou em emulador Android):
   ```bash
   flutter run -d chrome --web-port=8080
   ```

## 8. Alternativa de acesso a dados escolhida
* **Alternativa A — Persistência Local**, implementando CRUD completo com armazenamento persistente no dispositivo.

## 9. Informações sobre a persistência utilizada
Os dados são armazenados localmente por meio do pacote `shared_preferences` sob a chave `lista_treinos_v1`. A classe `TreinoService` serializa a lista de objetos `Treino` e seus respectivos `Exercicio` e `RegistroCarga` para uma string JSON (`jsonEncode`), garantindo que todas as fichas, marcações e históricos de peso sejam recuperados automaticamente ao fechar e reabrir o aplicativo.

## 10. Credenciais de demonstração
* Não se aplica. O aplicativo funciona de forma totalmente local e não exige autenticação externa.

## 11. Prints das Principais Telas

| Tela Inicial | Novo Treino |
| :---: | :---: |
| ![Tela Inicial](<docs/imagens/Tela Inicial.png>) | ![Tela de Novo Treino](<docs/imagens/Tela de Novo Treino.png>) |

| Execução do Treino | Gráfico de Evolução de Cargas |
| :---: | :---: |
| ![Tela de Execução do Treino](<docs/imagens/Tela do Treino.png>) | ![Tela de Gráfico de Evolução](<docs/imagens/Tela Evolução de Cargas.png>) |

## 12. Diagrama do Fluxo de Telas

![Fluxo de Telas](<docs/Fluxo de Telas.png>)

## 13. Recurso adicional: Evolução de Cargas com Gráficos Interativos
* **Finalidade:** Permitir que o usuário acompanhe visualmente seu ganho de força ao longo das sessões de treino.
* **Funcionamento:** Cada exercício possui uma lista interna (`historicoCargas`) que registra a carga inicial no momento do cadastro e adiciona um novo ponto com data sempre que o usuário atualiza o peso na tela de execução do treino. Na tela `EvolucaoGraficoScreen`, o usuário seleciona o exercício desejado e o componente `LineChart` desenha a curva de progressão entre a carga inicial e a carga atual.
* **Referências utilizadas:** Documentação oficial do pacote [`fl_chart`](https://pub.dev/packages/fl_chart) e exemplos de `LineChartData`.

## 14. Limitações conhecidas
* Os dados ficam armazenados apenas localmente no dispositivo/navegador utilizado, não havendo sincronização em nuvem entre diferentes aparelhos.
* Caso o histórico de cargas de um mesmo exercício ultrapasse dezenas de registros, o eixo horizontal do gráfico exibe o número sequencial da sessão para evitar sobreposição de rótulos.

## 15. Link do Vídeo
* **Demonstração do aplicativo:** [https://youtu.be/369YsL_o2Bk](https://youtu.be/369YsL_o2Bk)