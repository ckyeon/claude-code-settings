# 0234 — 2026-12-31 쓰이지 않는 effort 값, 끝난 runbook, 필요 없는 `.gitkeep`을 지운다

지금 쓰는 모델과 기기의 동작에 영향이 없는 것 세 가지를 지운다.

## effort 값 두 개

`user/shared/settings.json`에서 맨 위의 `effortLevel`과 `modelSettings`의 `claude-fable-5-1`을 지운다. 둘 다 `high`였다. 맨 위의 값은 ADR 0032가 `xhigh`로 넣었고, 2026-09-03에 commit `a7c70d8`이 ADR 없이 `high`로 낮췄다. 맨 위에 값을 두기로 한 ADR 0032와, `claude-fable-5-1`을 `high`로 두기로 한 ADR 0040, 0043, 0052의 결정이 여기서 끝난다. ADR 0052가 정한 `claude-opus-5`의 `xhigh`는 남긴다.

Claude Code 2.1.358이 요청에 넣는 effort를 모델 15개로 쟀더니, 두 값을 지워서 달라진 것은 Opus 4.7뿐이다. `high` 대신 모델 기본값인 `xhigh`로 돈다. 이 모델은 `/model` 목록에 없어서 ID를 직접 적어야 고를 수 있고, 남아 있는 세션 기록에도 없다.

- **맨 위의 값**: [문서](https://code.claude.com/docs/en/model-config#adjust-effort-level)에 따르면 user settings에 적은 이 값은 Opus 5.5, Sonnet 5.5, Haiku 5.5, Fable 5.2와 그 뒤 모델에 적용되지 않는다. 2026-12-01 이후 이 기기에서 돈 모델은 모두 여기에 든다.
- **`claude-fable-5-1`**: 이 모델의 기본값이 `high`다.
- **`claude-opus-5`**: 지우면 Opus 5가 `high`로 돈다. 같은 문서에 따르면 Opus 5.5나 5.6의 요청이 생물학 내용으로 안전 검사에 걸렸을 때 Claude Code는 Opus 5로 넘어간다. 그 세션을 나중에 이어서 열면 이 값이 적용되므로 남긴다.

## 노트북을 옮길 때 쓴 runbook

`docs/migration-2026-08-31.md`를 지운다. ADR 0035가 실행을 마쳤다고 닫은 기록이고, 새 기기를 준비하는 절차는 `README.md`와 `docs/machine-setup.md`에 있다. 이 문서를 `docs/`에 두기로 한 ADR 0024의 결정과, 이 문서의 Linear 언급을 그대로 두기로 한 ADR 0125의 마지막 항목이 여기서 끝난다. ADR 0024부터 0028까지에 있던 link는 파일 이름으로 바꿨다. 내용은 git 이력에서 읽는다.

```bash
git show d041c9a:docs/migration-2026-08-31.md
```

## `.gitkeep` 다섯 개

`.gitkeep`은 git이 빈 폴더를 담지 않아서 넣어 두는 빈 파일이다. 이 파일이 없어도 폴더가 생기는 다섯 곳에서 지운다.

- `user/shared/hooks`, `user/shared/rules`, `user/shared/skills`: 추적하는 다른 파일이 있다.
- `project-templates/nextjs/.claude/agents`, `project-templates/nextjs/.claude/commands`: `bin/apply-template`이 먼저 복사하는 `_base`에 같은 폴더가 있다. 지우기 전과 후에 template 다섯 종류를 빈 폴더에 적용했더니 결과가 같았다.

나머지 여덟 개는 그 폴더의 유일한 파일이라 남긴다. 다섯 개는 `install.sh`가 link를 거는 폴더에 있고, 세 개는 새 프로젝트에 빈 폴더를 만들어 주는 `_base`에 있다.
