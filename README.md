# 🌻 Fazenda Financeira – Cultivando o Futuro

Jogo educativo de fazenda em visão isométrica, feito para ensinar educação financeira de um jeito divertido: plantar, colher, vender, alugar uma barraca, crescer até ter uma empresa, criar animais e **visitar a fazenda dos amigos**.

Arte 3D em estilo de massinha. Jogo em **um único arquivo HTML**, sem instalar nada.

## ▶️ Como jogar
Abra o arquivo `index.html` no navegador (Chrome recomendado), ou o link da página no GitHub Pages. No começo o jogo pede o seu nome, que aparece na placa grande da sua fazenda.

## 👥 Amigos e missões do dia
- **Convidar amigos:** botão 👥 no topo. Você tem um código de 6 letras e um link de convite para mandar pelo WhatsApp.
- **Visitar amigos** e **ajudar a colher** as plantações prontas deles para ganhar moedas.
- **Missões do dia** (botão 📅): plantar, regar, colher, vender, cuidar dos animais, **visitar 5 amigos**, ajudar amigos e mais. Tem presente de login com sequência de 7 dias e um baú ao completar 5 missões.
- Sem servidor, o jogo roda em **modo demonstração** com amigos de teste. Para amigos de verdade, veja `supabase/LEIAME.md`.

## 🖼️ O que você poderá fazer
Estes prints mostram a fazenda no **nível máximo**: todas as terras compradas e produzindo, animais criando, barracas, lojas e empresas no centro e a aquaponia na praia.

### 1. Cada fazenda tem a placa grande com o nome do jogador
![Placa do jogador](prints/01-placa-do-jogador.png)

### 2. Terras compradas e plantações produzindo
![Fazenda](prints/02-fazenda.png)

### 3. Vila: barracas alugadas, lojas e empresas no centro
![Vila e barracas](prints/03-vila-e-barracas.png)

### 4. Aquaponia: a água dos peixes fertiliza as hortaliças
![Aquaponia](prints/04-aquaponia.png)

### 5. Morro Branco: praia, falésias e jangadas
![Praia](prints/05-praia-morro-branco.png)

### 6. Sede: prefeitura, praça, igreja, banco e comércio
![Sede](prints/06-sede.png)

### 7. Distritos: venda seus produtos para cada comunidade
![Distritos](prints/07-distritos.png)

### 8. Criação de animais: vaca, galinha, ovelha, cabra e mais
![Animais](prints/08-animais-e-celeiro.png)

## 💰 Educação financeira no jogo

| Tema | Onde aparece |
|---|---|
| Poupar e **juros compostos** | 🏦 Banco Rural, aba Poupança (rende 2% por minuto de jogo) |
| **Meta de poupança** | Banco, aba Poupança: escolha um valor ou o próximo lote e acompanhe a barra |
| **Orçamento: entradas e saídas** | 📊 Extrato (hoje e desde o início), com regra dos 20% e patrimônio |
| **Empréstimo, juros, multa e quitação antecipada** | Banco, aba Empréstimo (5 parcelas, 20% de juros, multa por atraso) |
| **Imprevistos e reserva de emergência** | ⚡ Eventos a partir do nível 3: quem tem reserva ou seguro passa sem sustos; quem não tem acaba endividado |
| **Seguro** | Banco, aba Seguro |
| **Oferta, procura e diversificar** | Preços do mercado mudam a cada dia do jogo (📈📉); distritos pedem um produto por dia |
| **Lucro, custo e valor agregado** | Fábricas, barracas e lojas do centro |
| **Mão de obra: salário e empreitada** | 👷 Equipe: capataz (salário adiantado) e ajudante por empreitada (fica com parte da colheita). Botão 🧺 *Lote todo* planta, rega ou colhe o lote inteiro |
| **Quiz** | 🏫 Escola Financeira: 65 perguntas (inflação, impostos, cooperativa, cartão, golpes, consumo consciente…) |
| Hábitos | Missões do dia: guardar na poupança e consultar o extrato |

## 🧪 Modo vitrine (para tirar seus próprios prints)
Abra o jogo com `?vitrine=1` no final do endereço, por exemplo `index.html?vitrine=1`. A fazenda aparece completa, no nível máximo. Esse modo **não lê nem grava** o seu jogo salvo.

## 🛠️ Modo teste (só para o criador)
Adicione `?teste=1` ao endereço para mostrar o botão de 1.000.000 de moedas no painel 🏆. Para os jogadores ele fica escondido.

## ✏️ Nome na placa
Toque no seu nome no canto superior esquerdo (ou na placa grande da fazenda) para mudar o nome. Só letras, números, espaço, ponto, traço e sublinhado são aceitos. A placa usa a fonte cursiva Dancing Script, que já vem junto do jogo (pasta `fonts`).

## 🎨 Créditos
Arte 3D gerada com Flow. Fonte Dancing Script (licença SIL OFL). Jogo e projeto: Prof. Carlos Tavares, Beberibe (CE).


## ⏳ Tempo de cultivo (tempo real)

| Cultura | Tempo | | Cultura | Tempo |
|---|---|---|---|---|
| Trigo | 5 min | | Abóbora | 1 dia |
| Flores | 15 min | | Tomate (aquaponia) | 1 dia |
| Alface (aquaponia) | 2 h | | Maracujá | 2 dias |
| Cenoura | 30 min | | Lavanda | 3 dias |
| Milho | 6 h | | Couve (aquaponia) | 8 h |
| Morango | 12 h | | | |

Regar encurta o tempo. Ao passar o mouse ou tocar num canteiro, o jogo mostra por 3 segundos o nome da cultura, a fase e quanto falta para colher.

## Solo, rotação e pragas
- Cada canteiro tem a saúde do solo (0–100%). Colher a mesma família (grãos, flores, raízes, frutos, folhas) em sequência gasta 20% do solo; alternar a família recupera 10% e dá chance de colheita em dobro.
- Solo abaixo de 50% pode perder a colheita. 🌱 Adubar recupera 35%.
- 🐛 Pragas surgem (mais em solo fraco ou monocultura) e estragam metade das colheitas. 🧪 Defensivo (Agropecuária) elimina e protege por 4 h.
