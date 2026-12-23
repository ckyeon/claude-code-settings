# 0210 — README에는 사람이 처음 읽을 내용만 두고, 관리 범위와 기기별 설정은 `docs/`로 옮긴다

README가 272줄까지 늘면서 설치 안내, 관리 범위 명세, 도구 설명서가 한 파일에 섞였다. 설치, 설정 변경, template 사용, 제거, 문제 해결만 README에 남기고 나머지는 옮기거나 지웠다.

- 항목별 관리 수준과 범위 밖 목록은 `docs/scope.md`로 옮겼다. ADR 0210 전의 ADR이 "README § Scope"라고 적은 것은 이제 이 파일을 가리킨다. README의 "Scope" 절을 원본으로 정한 ADR 0074의 결정을 바꾼다.
- ego lite, herdr, Slides 미리 보기, 지식 저장소 경로의 설정은 `docs/machine-setup.md`로 옮겼다. 전에는 `Quick start`에 이 절차가 없어서 그 단계만 따라 하면 빠뜨렸다. 이제 README의 5단계가 이 문서를 가리킨다.
- `Repo layout` tree는 `CLAUDE.md`의 "Repo at a glance"와 겹쳐서 지웠다. `bin/check-integrity`가 이 tree에서 template 종류를 읽던 검사도 뺐다. ADR 0115가 정한 목록 네 곳 가운데 하나다. README에서는 `apply-template` 명령의 주석만 검사한다.
- `bin/adopt`와 점검 도구의 설명은 `docs/PROVENANCE.md`와 `CLAUDE.md`에 있어서 지웠다.

## Considered Options

- **README 안에서 문장만 줄인다.** 파일은 늘지 않지만, 관리하는 항목이 늘 때마다 README가 다시 길어지므로 기각했다.
