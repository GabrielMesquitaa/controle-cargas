# Controle de cargas

Sistema da operação: Geral novas, Retidas SEFAZ, Parciais, Dados SEFAZ, folhas de impressão
por companhia e importação/exportação no formato da LISTAGEM DSB.

- Só entra quem tem login (e-mail e senha) **e** está na lista de acesso do banco.
- Todos que estão com o site aberto veem as mudanças dos outros na hora.

| Arquivo | Para que serve |
|---|---|
| `index.html` | O sistema |
| `config.js` | Endereço e chave pública do banco Supabase |
| `supabase.js` | Biblioteca do Supabase (vai junto para o site não depender de link externo) |
| `supabase-setup.sql` | Cria a tabela e as regras de acesso no Supabase |

> **Nunca** suba para este repositório planilhas, backups `.json`, o certificado A1,
> a senha do banco ou a chave `service_role` / `secret`. O repositório é público; os dados ficam só no Supabase.

---

## Passo a passo (uma vez só)

### 1. Banco no Supabase
1. Em https://supabase.com, **New project**: região **South America (São Paulo)**, senha do banco gerada e guardada num lugar seguro (o site não usa).
2. Em *Data access*: **Enable Data API** marcado, **Grant API access to new tables automatically** desmarcado, **Enable RLS on new tables automatically** marcado.

### 2. Tabela e regras
1. **SQL Editor → New query**.
2. Cole todo o `supabase-setup.sql`.
3. **No final, troque `SEU-EMAIL@exemplo.com`** pelos e-mails de quem vai usar: `('a@empresa.com'), ('b@empresa.com')`.
4. **Run** → deve aparecer "Success".

### 3. Logins da equipe
1. **Authentication → Users → Add user → Create new user**.
2. Mesmo e-mail que está na lista do passo 2, uma senha, e marque **Auto Confirm User**.
3. **Authentication → Sign In / Providers**: desligue **Allow new users to sign up**.

### 4. Ligar o site ao banco
1. **Project Settings → API** (ou **API Keys**).
2. Copie a **Project URL** e a chave **anon public** / **publishable**.
3. Cole as duas no `config.js`, no lugar de `COLE_AQUI_...`.

### 5. Publicar no GitHub Pages
1. No repositório: **Settings → Pages → Source: Deploy from a branch**, branch **main**, pasta **/ (root)** → **Save**.
2. Em 1–2 minutos o site fica em `https://SEU-USUARIO.github.io/NOME-DO-REPOSITORIO/`.
3. No Supabase, **Authentication → URL Configuration → Site URL**: coloque esse endereço.

### 6. Trazer os dados da versão do Claude
1. Abra a versão do Claude → **Importar / exportar → Baixar backup (.json)**.
2. Abra o site novo, entre com seu login → **Importar / exportar → Restaurar backup** e escolha o arquivo.
3. Confira as abas. Depois disso, use só o site novo para não ter duas versões diferentes.

---

## No dia a dia
- **Incluir alguém:** crie o login (passo 3) e rode no SQL Editor:
  `insert into public.equipe_acesso (email) values ('pessoa@empresa.com');`
- **Tirar alguém:** `delete from public.equipe_acesso where email = 'pessoa@empresa.com';`
  e apague o usuário em **Authentication → Users**.
- **Trocar senha:** **Authentication → Users** → no usuário, **Send password recovery** ou defina uma nova.
- **Backup:** de vez em quando, **Baixar backup (.json)** e guarde fora do GitHub (ex.: pasta da empresa).

## Bom saber
- **O Supabase grátis pausa o projeto depois de 7 dias sem acesso.** Os dados não somem: no painel, **Restore project**. Com uso diário isso não acontece.
- Cada registro guarda **quando** e **quem** (e-mail do login) alterou por último, além do histórico dentro do sistema.
- A consulta na SEFAZ e o rastreio das companhias continuam por link: os sites exigem captcha ou bloqueiam acesso automático.
