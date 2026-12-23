# 0212 — ADR 0210과 0211의 변경을 리뷰해 찾은 문제를 고친다

- `docs/machine-setup.md`가 herdr 설정을 선택 사항처럼 적었다. hook이 공용 `settings.json`에 있어 모든 Mac에 필요하다고 고쳤다.
- README가 `user/` 아래는 모두 symlink라고 적었다. 선언만 하는 `plugins/`와 `mcp/`를 예외로 적었다.
- README를 줄이면서 빠진 skill과 hook 추가 방법, 점검 도구 안내를 짧게 되살렸다. template을 적용한 뒤 commit할 파일에 `STATUS.md`를 더했다.
- `bin/apply-template`의 docstring이 `--help`와 같은 복사 규칙을 되풀이해서, 규칙은 `--help`에만 두었다.
- ADR 0210에 바꾼 결정의 번호(ADR 0074, ADR 0115)를 더하고, ADR 0211에서 규칙이 README에만 있었다는 틀린 서술을 고쳤다.
