param(
  [string]$ArkersoftToken = $env:ARKERSOFT_GH_TOKEN,
  [string]$CivalskiToken = $env:CIVALSKI_GH_TOKEN
)

$ErrorActionPreference = "Stop"
$repoId = "R_kgDOTDLOBA"
$categoryId = "DIC_kwDOTDLOBM4DBzoZ"
$discussions = @(
  @{ title = "Galaxy Brain setup #1"; body = "Qual a melhor forma de organizar projetos no portfolio?" },
  @{ title = "Galaxy Brain setup #2"; body = "Como destacar skills tecnicas no portfolio?" }
)

function Invoke-GhGraphql {
  param([string]$Token, [hashtable]$Payload)
  $json = $Payload | ConvertTo-Json -Depth 6 -Compress
  $json | gh api graphql --input -
  if ($LASTEXITCODE -ne 0) { throw "GraphQL failed" }
}

if (-not $ArkersoftToken) {
  $ArkersoftToken = gh auth token 2>$null
  if ((gh api user --jq .login) -ne "Arkersoft") {
    Write-Host "Defina ARKERSOFT_GH_TOKEN ou rode: gh auth switch (conta Arkersoft)"
    exit 1
  }
}

if (-not $CivalskiToken) {
  Write-Host "Usando gh auth token atual para respostas (conta Civalski)"
  $CivalskiToken = gh auth token
}

$answers = @(
  "Organize por categorias (frontend, backend, design) e use cards com links para demo e codigo.",
  "Crie uma secao de skills com niveis praticos e exemplos de projetos onde cada skill foi aplicada."
)

$i = 0
foreach ($d in $discussions) {
  $i++
  $createQuery = @"
mutation(`$categoryId: ID!, `$title: String!, `$body: String!) {
  createDiscussion(input: {repositoryId: "$repoId", categoryId: `$categoryId, title: `$title, body: `$body}) {
    discussion { id number url }
  }
}
"@
  $env:GH_TOKEN = $ArkersoftToken
  $created = gh api graphql -f query=$createQuery -f categoryId=$categoryId -f title=$d.title -f body=$d.body | ConvertFrom-Json
  $discussionId = $created.data.createDiscussion.discussion.id
  $discussionUrl = $created.data.createDiscussion.discussion.url
  Write-Host "Discussion $i criada: $discussionUrl"

  $answerQuery = 'mutation($discussionId: ID!, $body: String!) { addDiscussionComment(input: {discussionId: $discussionId, body: $body}) { comment { id url } } }'
  $env:GH_TOKEN = $CivalskiToken
  $answered = gh api graphql -f query=$answerQuery -f discussionId=$discussionId -f body=$answers[$i-1] | ConvertFrom-Json
  $commentId = $answered.data.addDiscussionComment.comment.id
  Write-Host "Resposta Civalski: $($answered.data.addDiscussionComment.comment.url)"

  $markQuery = 'mutation($commentId: ID!) { markDiscussionCommentAsAnswer(input: {id: $commentId}) { comment { id isAnswer } } }'
  $env:GH_TOKEN = $ArkersoftToken
  gh api graphql -f query=$markQuery -f commentId=$commentId | Out-Null
  Write-Host "Marcada como accepted answer."
}

Remove-Item Env:GH_TOKEN -ErrorAction SilentlyContinue
Write-Host "Galaxy Brain base concluido (2 accepted answers)."
