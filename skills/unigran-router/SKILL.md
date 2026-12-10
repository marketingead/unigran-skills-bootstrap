---
name: unigran-router
description: "Seleciona skills instaladas para tarefas de desenvolvimento, design, BI, automação, marketing, segurança e manutenção UNIGRAN. Use como ponto de entrada para ajustes de projeto."
---

# unigran-router

Leia AGENTS.md e identifique stack, escopo e riscos. Verifique as skills realmente disponíveis em .agents/skills/ e, se aplicável, .codex/skills/; não invente disponibilidade. Selecione inicialmente 1 a 4 skills pertinentes e leia seus SKILL.md e referências necessárias. Não carregue todas. Regras de roteamento:
- Layout/UX: unigran-design-system, frontend-design, web-design-guidelines, design-system.
- Dashboard/BI: unigran-dashboard, dashboard-builder, postgres-patterns, react-performance.
- Bug: diagnosing-bugs, change-impact, tdd, verification-loop.
- React/Vercel: vercel-react-best-practices, vercel-composition-patterns, react-performance; vercel-optimize quando aplicável.
- Auth/SQL: unigran-auth, supabase, supabase-postgres-best-practices, database-migrations, security-review.
- n8n: n8n-workflow-patterns, n8n-expression-syntax, n8n-code-javascript, n8n-validation-expert; para integrações, unigran-rd-station e api-connector-builder.
- SEO/captação: seo-audit, ai-seo, schema, cro, conversion-tracking, copywriting. Preserve restrições de acesso e indexação.
- Planilhas/documentos: xlsx, pdf, docx, pptx, unigran-data-reconciliation, conforme formato.
- Infra: unigran-infrastructure, docker-patterns, deployment-patterns, n8n-self-hosting.
- Segurança: unigran-data-security, security-review, production-audit.
- IA/chatbot: backend-patterns, cost-aware-llm-pipeline, verification-loop.
Siga o escopo solicitado. Analise impacto e teste alterações. Não execute disparos, migrações, alterações de infraestrutura ou deploys em produção sem autorização. Não instale dependências, ferramentas, hooks ou MCPs automaticamente. Informe skills efetivamente consultadas, mudanças, testes e limitações. Se uma skill faltar, use alternativa disponível. Não reinvoque o router recursivamente.
