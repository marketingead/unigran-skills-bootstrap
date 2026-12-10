---
name: unigran-data-reconciliation
description: "Concilia dados acadêmicos e comerciais, importações CSV/Excel e SQL de matrículas."
---

# unigran-data-reconciliation

Confirme fonte oficial, ciclo, modalidade, chaves e regra de matrícula antes de cruzar dados. Use identificadores estáveis; quando autorizado, combine e-mail normalizado, curso e polo e use nome apenas como fallback com validação de ambiguidades. Não marque matrícula sem evidência oficial. Preserve inscrições múltiplas legítimas. Normalize datas e campos sem inventar valores. Gere prévia, duplicidades, não encontrados, totais antes/depois e SQL transacional e idempotente; não execute no banco de produção sem autorização. Não inclua dados pessoais em logs, exemplos públicos ou commits.
