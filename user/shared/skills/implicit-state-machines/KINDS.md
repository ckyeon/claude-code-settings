# 대상 종류별로 볼 것

해당하는 절만 읽는다. 대상이 여러 종류에 걸치면 해당하는 절을 모두 읽는다. 절차 문서와 그 문서가 부르는 script가 그런 예다.

## 앱 UI

- holder: loading flag와 submitting flag, nullable data field와 error field, 유일한 guard로 쓰인 비활성 버튼, 진행 중인 요청의 handle.
- 시험할 event: 두 번 클릭이나 두 번 제출, 새 요청보다 늦게 도착한 옛 요청의 응답, 요청 도중의 이동이나 unmount, busy flag를 켜고 끄는 사이의 early return이나 예외.
- 흔한 수단: 흐름마다 status 값을 하나 두고, 데이터는 그것이 필요한 state에만 붙인다.

## 서버와 API

- holder: DB의 status column과 nullable timestamp, idempotency key, queue message의 ack 여부, session과 cache.
- 시험할 event: 두 번 온 webhook이나 message, 순서가 바뀐 webhook, 같은 record를 동시에 고치는 두 요청, DB commit과 외부 호출 사이의 종료.
- 흔한 수단: 현재 status를 조건으로 건 update, unique constraint를 둔 idempotency key, 외부로 보낼 message를 DB 변경과 같은 transaction에 적어 두는 outbox.

## CLI 도구

- holder: 실행과 실행 사이에 도구가 쓰는 파일(lock, cache, 일부만 쓴 출력, 임시 디렉터리, 생성한 설정), 환경 변수, 호출한 쪽이 읽는 exit code.
- 시험할 event: 파일을 쓰는 도중의 중단, 같은 명령을 두 번 실행, 두 실행이 동시에 돎, 의존하는 명령보다 먼저 실행.
- 입력을 출력으로 바꾸기만 하는 한 번의 실행은 후보에서 뺀다.
- 흔한 수단: 최종 파일과 같은 파일 시스템의 임시 경로에 쓴 다음 rename, 진행 상황을 시작할 때 읽는 한 곳에 두기, 다시 실행해도 같은 결과, 순서가 틀린 명령은 빠진 단계를 말하는 메시지와 함께 거부.

## agent 절차 문서

skill, runbook, agent가 따르는 prompt가 여기에 든다.

- holder: agent가 마친 단계, 통과한 검사, 절차가 쓰는 파일, version control 상태, 사용자가 앞서 한 답. 대부분 agent의 context에만 있다.
- 신호: 단계의 조건이 그 단계에서 멀리 떨어져 있음, 끝 조건이나 시도 횟수 상한이 없는 반복, 앞 단계가 돌았다고 가정하는 단계, 실패하거나 사용자가 거절했을 때 끝내는 단계가 없음, 같은 것을 정하는 두 절.
- 시험할 event: 사용자가 도중에 거절하거나 요청을 바꿈, tool이나 script의 실패, context가 compaction된 뒤의 재개, 같은 일로 절차를 두 번 시작.
- 흔한 수단: 단계마다 들어가는 조건과 나가는 조건, agent가 복사해 체크하는 checklist, "이 검사가 실패하면 N단계로 돌아간다", 끝 state 목록. 꼭 지켜야 할 규칙은 그것을 강제하는 script나 hook에 둔다. 산문으로는 잘못된 state를 표현할 수 없게 만들지 못한다.
- leave alone: 여러 접근이 맞는 열린 단계. state로 고정하면 과제에 필요한 판단이 사라진다.

## 인프라

- holder: resource status field, 표시로 쓰는 tag나 label, lock record, 배포 script의 단계 순서, DNS record나 설정의 version.
- 먼저 controller마다 level-based인지 edge-based인지 가른다. level-based는 지금 관찰한 state를 읽고 선언한 state로 맞추고, edge-based는 보이는 변화마다 반응한다. 모든 변화를 봤다고 가정하는 edge-based 코드가 볼 곳이다.
- 시험할 event: 오래전에 한 검사로 행동하는 단계, 서로 다른 version을 적용하는 두 actor, idempotent하지 않은 단계의 재시도, 다른 actor가 아직 쓰는 것을 지우는 정리.
- 흔한 수단: version에 대한 compare-and-set, idempotent한 단계, client가 해석해야 하는 phase field 하나 대신 관찰을 보고하는 condition.

## 데이터 파이프라인

- 변환 자체는 보통 state machine이 아니다. 그 주변의 lifecycle을 본다: 실행별이나 partition별 status, 재시도, backfill, 일부만 쓴 출력, "처리함" 표시, watermark.
- 시험할 event: 출력 일부를 쓰고 실패한 task, 같은 실행을 두 번, 늦거나 중복된 입력 batch, 정기 실행 옆에서 도는 backfill.
- 흔한 수단: 따로 둔 표시 대신 orchestrator의 task state를 쓰고, 쓰기를 partition마다 idempotent하고 atomic하게 한다. idempotent한 쓰기는 다시 실행할 때의 중복을 막고, atomic한 쓰기는 일부만 쓴 출력을 막는다.

## 업무 프로세스

- holder: ticket이나 record의 status field, spreadsheet column, 승인 메일, 사람마다의 기억.
- 시험할 event: 취소 뒤에 온 승인, 두 사람이 같은 단계를 함, 승인 뒤에 바뀐 요청, 답하지 않는 외부.
- illegal처럼 보이는 state 상당수가 unwanted다. 초과 예약이나 떠난 사람을 기다리는 요청이 그 예다. 표현할 수 있게 두고, 각각에 담당자, 검사, 벗어날 기한을 둔다.
- 흔한 수단: 허용하는 transition을 옆에 적은 status field 하나, 성공과 실패의 끝 state, 기다리는 state마다 timeout 경로.
