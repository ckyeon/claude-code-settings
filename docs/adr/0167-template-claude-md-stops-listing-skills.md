# 0167 — 2026-12-02 nextjs와 phaser template의 CLAUDE.md가 skill을 나열하지 않음

nextjs template `CLAUDE.md`는 skill 주제를 모두 나열했고, phaser template `CLAUDE.md`는 skill 개수(28)와 주제 몇 개를 적었다. 둘 다 skill을 더하거나 뺄 때마다 손으로 고쳐야 했다. ADR 0145 후속에도 nextjs 쪽 개수가 실제와 맞지 않았던 일이 기록돼 있다. Claude Code는 skill의 이름과 description을 context에 올리므로 목록이 없어도 Claude가 잃는 정보는 없다. 두 문장을 skill이 description을 보고 자동으로 trigger된다는 안내로 바꿨다. ADR 0165 리뷰에서 나온 지적이다.
