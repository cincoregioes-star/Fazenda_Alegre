# Servidor de amigos (Supabase)

**Já ligado:** o jogo aponta para o projeto `fazenda-financeira` (Supabase, região São Paulo), com o `schema.sql` aplicado. Os passos abaixo valem se você quiser criar outro projeto.

O jogo funciona sozinho, sem servidor. Em **modo demonstração** ele mostra 3 amigos de teste.
Para ter amigos de verdade, ligue o jogo a um projeto Supabase:

1. Crie um projeto no Supabase.
2. No **SQL Editor**, cole e rode todo o arquivo `schema.sql` desta pasta.
3. Em **Project Settings → API**, copie a **Project URL** e a chave **anon / publishable**.
4. No arquivo `index.html`, procure por `const SUPA=` e preencha:

   ```js
   const SUPA={url:'https://SEU-PROJETO.supabase.co',key:'SUA-CHAVE-ANON'};
   ```

A chave anon pode ficar no código do jogo: as tabelas ficam trancadas (RLS ligada, sem políticas) e o acesso passa só pelas funções do `schema.sql`.

## Como funciona
- **Sem login.** Cada jogador recebe um `id` e um `segredo` aleatórios, guardados só no aparelho dele (o banco guarda apenas o hash do segredo).
- **Código de amigo** de 6 letras. Quem digita o código vira amigo nos dois sentidos, e quem convidou ganha 100 moedas.
- **Visitar:** o jogo envia uma "foto" da fazenda (plantações, construções, barracas) a cada 45 s. Só amigos podem ver.
- **Ajudar a colher:** até 8 ajudas por dia em cada amigo. Quem ajuda ganha moedas e o dono da fazenda ganha 3 moedas por ajuda, entregues quando ele abrir o jogo.
