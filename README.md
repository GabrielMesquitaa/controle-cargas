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
| `supabase-acesso.sql` | Pedidos de acesso: quem cria login espera alguém liberar |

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
1. **SQL Editor → New query**: cole o `supabase-acesso.sql` e clique em **Run**.
2. **Authentication → Sign In / Providers → Email**: deixe **Allow new users to sign up** ligado e desligue **Confirm email** (o Supabase grátis manda poucos e-mails por hora).
3. Cada pessoa abre o site → **Não tem login? Criar conta** → e-mail e senha.
4. Ela vê **Aguardando liberação**. Quem já tem acesso abre **Equipe → Acesso ao sistema** e clica em **Liberar**.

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
- **Incluir alguém:** a pessoa cria a conta no site e alguém da equipe clica em **Liberar** em **Equipe → Acesso ao sistema**.
- **Tirar alguém:** **Equipe → Acesso ao sistema → Tirar acesso**. Para apagar o login também: **Authentication → Users**.
- Só libere quem você conhece: qualquer pessoa com o link pode criar uma conta e aparecer na lista de espera.
- **Trocar senha:** **Authentication → Users** → no usuário, **Send password recovery** ou defina uma nova.
- **Backup:** de vez em quando, **Baixar backup (.json)** e guarde fora do GitHub (ex.: pasta da empresa).

## Bom saber
- **O Supabase grátis pausa o projeto depois de 7 dias sem acesso.** Os dados não somem: no painel, **Restore project**. Com uso diário isso não acontece.
- Cada registro guarda **quando** e **quem** (e-mail do login) alterou por último, além do histórico dentro do sistema.
- A consulta na SEFAZ e o rastreio das companhias continuam por link: os sites exigem captcha ou bloqueiam acesso automático.
