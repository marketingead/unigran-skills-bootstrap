# Guia de uso no Codex

Instale na raiz do projeto e abra uma nova sessao. Use `$unigran-router` antes do pedido ou descreva o ajuste naturalmente. A selecao automatica e orientada por AGENTS.md e depende das skills instaladas; nao e um mecanismo de execucao independente.

| Tarefa | Exemplo de prompt |
|---|---|
| Layout | `$unigran-router Melhore o layout seguindo a identidade UNIGRAN e o estilo Apple, preservando funcionalidades.` |
| BI | `$unigran-router Melhore indicadores e filtros e valide os calculos.` |
| Bug | `$diagnosing-bugs $verification-loop Reproduza e corrija este erro.` |
| Supabase | `$unigran-router Revise SQL, RLS e indices; nao execute migrations em producao.` |
| n8n | `$unigran-router Revise este workflow, expressoes e tratamento de erros.` |
| SEO | `$unigran-router Audite SEO e GEO sem tornar o site publico.` |
| Landing page | `$unigran-router Melhore a conversao e a experiencia mobile.` |
| Deploy | `$production-audit $verification-loop Revise o projeto antes de publicar, sem fazer deploy.` |
| Dados | `$unigran-router Concilie os arquivos, gere previa e SQL seguro.` |

Ao final, solicite as skills efetivamente consultadas, arquivos alterados, testes e limitacoes. Se uma skill estiver ausente, reinstale o pacote ou utilize uma alternativa. Nao inclua dados de alunos ou credenciais em exemplos e commits.
