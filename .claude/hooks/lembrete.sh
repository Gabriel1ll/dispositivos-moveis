#!/usr/bin/env bash
# UserPromptSubmit: injeta os lembretes do CLAUDE.md conforme o tipo de pedido.
# Pedido que não se encaixa em nenhum não recebe nada: lembrete em toda
# mensagem vira ruído e deixa de ser lido.

set -euo pipefail

payload=$(cat)
prompt=$(printf '%s' "$payload" | jq -r '.prompt // ""' 2>/dev/null || echo "")
prompt_lower=$(printf '%s' "$prompt" | tr '[:upper:]' '[:lower:]')

matches() {
  printf '%s' "$prompt_lower" | grep -qE "$1"
}

parts=()

if matches '(implement|funcionalidade|feature|refator|corrig|\bbug\b|teste|\btest|tela|signal|computed|effect|banco|sqlite|cri(a|ar) |adicion|alter|mud(a|ar) )'; then
  parts+=("CÓDIGO (CLAUDE.md §3–§5, §8): branch ian/desenvolvimento. Plano em .planning/NNN-nome.md antes. Teste primeiro (store com fakes, tela também no tamanho de celular). Estado só em signal/computed/effect no AppStore; derivado é computed, nunca cálculo na tela; ler .value dentro do builder do SignalBuilder; dispose de signals e effects locais. Dinheiro em centavos int. Schema ou dependência nova: perguntar antes. Zero comentário novo em lib/ (testes podem). Antes de 'pronto': flutter analyze, flutter test, atualizar README e docs/guia-do-projeto.md.")
fi

if matches '(commit|\bpush\b|\bpr\b|pull request)'; then
  parts+=("GIT (CLAUDE.md §7): só commitar com pedido explícito NESTA mensagem. Conventional commits, um por assunto lógico; git add arquivo por arquivo. pubspec.lock mudado só pelo SDK local fica fora. Nada de push sem pedido; nunca force push. PR só com --base main explícito. Repositório público: nada pessoal nos arquivos.")
fi

if matches '(vídeo|video|arguição|arguicao|professor|apresenta|relato)'; then
  parts+=("ENTREGAS (CLAUDE.md §1): vídeo da Entrega 2 até 3 min e da Entrega 3 até 2 min, sem código-fonte, mostrando CRUDs, persistência e Signals. Fonte de consulta: docs/guia-do-projeto.md — mantê-lo fiel ao código.")
fi

[ "${#parts[@]}" -eq 0 ] && exit 0

reminder=$(printf '%s\n' "${parts[@]}")
jq -nc --arg ctx "$reminder" '{hookSpecificOutput: {hookEventName: "UserPromptSubmit", additionalContext: $ctx}}'
