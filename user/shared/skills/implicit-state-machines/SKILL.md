---
name: implicit-state-machines
description: implicit state machine(숨은 상태 기계)을 찾아 근거와 함께 보고하고, 사용자가 고른 것만 명시적으로 바꾼다. 사용자가 implicit state machine을 찾으라고 하거나 state machine을 명시적으로 만들라고 할 때, 서로 모순될 수 있는 flag, 멈춘 state, 중복 처리, 늦게 온 응답 같은 state 버그를 찾아 달라고 할 때, 기능을 마친 뒤 그 변경에서 state가 꼬이는 곳을 점검할 때 쓴다. 대상은 앱 코드, CLI 도구, skill이나 runbook 같은 절차 문서, 인프라, 데이터 파이프라인, 업무 프로세스다.
---

# implicit state machine 찾기

대상에서 implicit state machine을 찾고, 하나마다 그대로 둘지(leave alone), 문서로만 적을지, 명시적으로 바꿀지 정한다. 1단계는 읽기만 하고 보고서로 끝나며, 2단계는 사용자가 보고서에서 고른 항목만 바꾼다. "모두 찾아 고쳐라"는 요청에도 1단계 보고서부터 낸다. 찾은 것을 한 번에 다 바꾸면 변경이 커지고, 그대로 두는 편이 나은 항목까지 바뀐다.

## 정의

- **state**: 대상이 기억하는 과거 가운데 다음 반응을 바꾸는 것. 서로 다른 두 이력을 거친 뒤 어떤 입력이 와도 반응이 같으면 두 이력 뒤의 state는 같다. 반응이 달라지는 입력이 하나라도 있으면 다르다.
- **event**: state를 바꿀 수 있는 모든 것. 사용자 행동, 명령, 메시지, timer, tool 결과, 실패, 재시도, 사람의 결정이 여기에 든다.
- **transition**: "state A에서 event E가 오고 guard G가 참이면, state B로 가며 action X를 한다."
- **holder**: state의 일부를 들고 있는 곳. boolean, nullable field, status 문자열과 column, counter, timer, 파일과 디렉터리, lock 파일, 환경 변수, 호출 순서가 여기에 든다. agent가 따르는 절차라면 agent가 이미 했다고 믿는 단계도 holder다.
- **implicit state machine**: 대상이 지키는 state와 transition을 한곳에 적어 두지 않은 것. state가 holder 여럿에 나뉘어 있거나, 아무도 state로 보지 않는 holder에 있다.
- **잘못된 state**는 셋으로 나눈다. 고치는 방법이 서로 다르다.
  - **illegal**: 생기면 안 된다. 표현할 수 없게 한다.
  - **unwanted**: 외부 세계나 사용자 때문에 정당하게 생길 수 있다. 표현할 수 있게 두고, 감지해서 벗어날 길을 더한다.
  - **stuck**: 도달할 수 있는데 나가는 event가 없다. 나가는 transition을 더한다.

## 1단계: 찾기

이 단계는 읽기만 한다. 사용자가 변경이나 기능을 가리키면 그 변경이 바꾼 파일에서 시작하고, 그 파일이 건드리는 holder는 변경 밖까지 따라간다. 숨은 state는 변경 밖에 걸쳐 있는 경우가 많다. 가리킨 것이 없으면 프로젝트 전체가 대상이다. 같은 event에 이력에 따라 반응이 달라지는 곳을 찾고, 그 이력의 holder를 모두 찾는다. 대상 종류별로 볼 holder와 시험할 event는 [KINDS.md](KINDS.md)의 해당 절에 있다.

다음은 후보에서 빼고, 보고서의 leave alone 목록에 한 줄 이유와 함께 적는다.

- 어느 값에서 어느 값으로나 바뀔 수 있는 값 하나: counter, toggle, text field 하나
- 출력이 입력에만 달린 순수 변환
- 연속량. 문턱에서 동작이 바뀌면 후보다.
- 모든 조합에 뜻이 있는, 서로 독립인 값
- 관찰한 condition을 읽고 선언한 목표로 맞춰 가는 reconciler. 중간 변화를 모두 봤다고 가정하는 코드는 후보다.

남은 후보마다 다음을 낸다.

1. **holder**: state의 일부를 든 곳마다 file:line, 또는 절과 단계.
2. **transition table**: 의도한 state 목록, 그리고 from, event, guard, to, 위치를 열로 둔 표.
3. **뜻 없는 조합**: holder 값을 조합했을 때 의도한 state 어디에도 해당하지 않는 조합을 이름으로 적는다.
4. **도달 순서**: 주장하는 illegal, unwanted, stuck state마다 진입점에서 그 state까지의 event 순서. 단계마다 위치를 달고, 확인 없이 넘어가는 단계를 짚는다. 순서를 만들지 못하면 그 주장에 "도달을 보이지 못함"을 붙인다.
5. **처리하지 않는 event**: 두 번, 늦게, 순서 없이, 다른 transition 도중에 올 수 있는 event와 정리를 건너뛰는 종료. 대상의 환경이 실제로 만드는 것만 적고, 그것을 어디서 알았는지 쓴다.
6. **영향**: 사용자, maintainer, 운영자, 대상을 읽거나 움직이는 agent 가운데 영향을 받는 쪽만, 각각 무엇을 겪는지 적는다.
7. **권고**: 아래 수단 가운데 하나를 권고로 두고, 비용(더할 코드, maintainer가 새로 배울 개념, 건드리는 계약, 성능)을 적는다. 빠진 state가 문제의 원인이면 그 state를 명시하는 수단을 권고로 두고, 가장 작은 수정은 비용과 함께 선택지로 적는다. 그 밖에는 해를 없애는 가장 가벼운 수단을 권고로 둔다. state machine library는 nested state나 parallel state가 필요할 때만 쓴다.
   - leave alone
   - 문서만: transition table을 코드나 절차 옆에 적는다
   - 뜻 없는 조합을 표현할 수 없게 한다: flag 여럿 대신 tagged value 하나
   - 모든 transition을 한 함수나 table로 모으고, 목록에 없는 transition을 거부한다
   - 표현을 바꿀 수 없는 곳(저장된 데이터, 외부 시스템)에 guard나 compare-and-set을 둔다
   - unwanted state를 표현할 수 있게 두고 감지와 출구를 더한다

조사하다 생긴 의심 하나하나가 lead다. lead마다 결말을 하나로 정한다: finding, 사용자에게 물을 질문, cleared, not checked. cleared에는 그 lead가 문제가 아님을 보여 주는 줄이나 단계를 인용한다. "다른 층이 막는다"나 "재시도가 회복한다"는 그것을 보장하는 코드나 단계를 인용할 때만 cleared다. 아무것도 보고하지 않는 영역이 있으면 거기서 확인한 것을 적는다.

모든 lead가 네 결말 중 하나로 끝나고 모든 finding에 holder, transition table, 도달 순서가 있으면 1단계가 끝난다.

## 보고서

맨 위에 finding 요약 표를 둔다. 열은 순위, 한 줄 설명, 주요 holder, 권고다. 순위는 피해가 큰 순서로 매긴다. 그 아래에 finding마다 1~7을 적고, 끝에 질문, cleared, not checked, leave alone 목록을 둔다. 증거가 뒷받침하는 것만 적는다. 도달할 수 있는 문제 몇 개가 긴 목록보다 쓸모 있다.

보고서를 낸 다음 2단계로 가져갈 항목을 사용자에게 묻는다. 사용자가 항목을 고르면 2단계를 시작하고, 고른 항목이 없으면 보고서로 끝낸다.

## 2단계: 바꾸기

사용자가 고른 항목마다 따로 바꾼다.

1. 바꾸기 전에 현재 동작을 고정한다. 코드는 현재 동작을 확인하는 테스트를 쓰고 그 테스트가 통과하는 것을 본다. 문서나 프로세스는 절차를 한 번 따라가 본 기록으로 남긴다.
2. 권고를 적용한다.
3. 외부 계약을 지킨다: 저장된 값, API와 wire 형식, CLI flag, exit code와 출력 형식, 파일 형식, 다른 문서가 가리키는 단계 이름. 계약을 바꿔야 하면 멈추고 사용자에게 묻는다.
4. 바뀐 동작을 모두 적는다. illegal state나 stuck state를 닫는 것도 동작 변경이다.
5. 바꾼 뒤의 코드나 절차가 받는 transition과 그것을 확인하는 테스트나 실행을 보인다. 닫은 잘못된 state마다 하나씩 넣는다.

항목마다 1~5를 마치고 테스트나 실행이 통과하면 그 항목이 끝난다.
