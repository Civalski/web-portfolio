# Galaxy Brain — passos com Arkersoft (helper)

Discussions já estão habilitadas em `web-portfolio`.

## Pré-requisito

1. Entrar na conta **Arkersoft** e aceitar convites:
   - https://github.com/Civalski/coletivarte/invitations
   - https://github.com/Civalski/web-portfolio/invitations

2. Autenticar `gh` como Arkersoft (ou usar `GH_TOKEN` da conta helper).

## Fluxo (repetir 2x)

1. **Arkersoft** cria uma Discussion em Q&A (`categoryId`: `DIC_kwDOTDLOBM4DBzoZ`).
2. **Civalski** responde com uma resposta útil.
3. **Arkersoft** marca a resposta de Civalski como **Accepted Answer**.

## Comandos (Arkersoft cria discussion)

Salve em `create-discussion.json`:

```json
{
  "query": "mutation($categoryId: ID!, $title: String!, $body: String!) { createDiscussion(input: {repositoryId: \"R_kgDOTDLOBA\", categoryId: $categoryId, title: $title, body: $body}) { discussion { number url } } }",
  "variables": {
    "categoryId": "DIC_kwDOTDLOBM4DBzoZ",
    "title": "Galaxy Brain setup #1",
    "body": "Qual a melhor forma de organizar projetos no portfolio?"
  }
}
```

```powershell
gh api graphql --input create-discussion.json
```

Depois Civalski responde na URL da discussion. Arkersoft marca como accepted answer na UI.

Meta: **2 respostas accepted** = Galaxy Brain base.
