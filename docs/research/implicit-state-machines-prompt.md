# implicit state machine 프롬프트 조사

조사일은 2026-12-08이다. 아래 사실은 모두 이날 직접 연 자료에서 가져왔고, 열지 못한 자료는 "확인하지 못한 것"에 모았다.

조사 대상 프롬프트(원문 그대로):

> Find all of the implicit state machines in my app (there are probably a ton). Make the best decision that will elevate all three: the user experience (UX), developer experience (DX), and agent experience (AX) always, without breaking anything. Also, make state machines explicit.

근거 수준은 다음 네 가지로 적는다.

- **1차**: 주장한 당사자의 글, 논문, 표준, 공식 문서, 저장소 기록을 직접 열어 확인했다.
- **2차**: 다른 사람이 옮긴 글로만 확인했다. 원문은 열지 못했다.
- **일화**: 측정 없이 개인이 보고한 경험이다. 1차나 2차와 함께 붙는다.
- **추론**: 이 문서를 쓰면서 자료를 근거로 내린 판단이다. 자료가 직접 말하지는 않는다.

용어: 이 문서는 state, event, transition, guard, invariant를 영어로 쓴다. 명시적(explicit) state machine은 state와 transition을 한곳에 적어 둔 state machine이고, implicit state machine은 그 반대다.

## 질문별 결론

1. **출처**: 첫 문장은 tldraw 창업자 Steve Ruiz가 2026-10-31 X에 올린 한 줄이다. UX·DX·AX 문장은 2026-11-08 Voxyz_ai 판에서, "(there are probably a ton)"은 2026-11-09 Kent C. Dodds 판에서 처음 보이고, 마지막 문장 "Also, make state machines explicit."이 들어간 원문은 찾지 못했다. 효과 주장은 대부분 X 일화이고, 측정은 Stately의 자체 비교 하나뿐인데 거기서 첫 문장만 쓴 프롬프트는 정답 목록 항목의 31%를 찾았다.
2. **이론**: implicit state machine은 코드가 state와 transition을 지키는데 그것을 한곳에서 가리킬 수 없는 경우다. 1차 자료는 명시적 state machine이 도달할 수 있는 잘못된 조합을 없애고 정의하지 않은 동작을 거부하게 해 준다고 말하고, 값 하나짜리 state, 순수 변환, 연속량, level-based 조정 루프, 업무상 필요한 unwanted state에서는 맞지 않거나 해가 된다고 말한다.
3. **LLM 관점**: LLM의 작업 흐름을 코드로 짠 state machine으로 통제하면 두 benchmark에서 성공률이 오르고 비용이 줄었다는 논문(StateFlow, COLM 2024)과, 상태 버그 전용 지시를 넣으면 찾는 버그가 늘었다는 업체 자체 측정 둘이 있다. 프롬프트에 "state machine"이라는 틀을 말로 넣는 것만으로 결과가 좋아지는지 시험한 자료는 찾지 못했다.
4. **평가**: 원 프롬프트는 모델이 이미 아는 개념의 이름을 불러, 줄 단위 검토가 놓치는 여러 줄의 조합으로 주의를 돌린다. 그러나 무엇을 셀지 기준, 찾은 것마다 낼 근거, "그대로 둔다"는 선택지, "without breaking anything"을 확인할 수단이 없고, 마지막 문장은 모든 후보를 한 번에 고치라는 허가로 읽힌다. event가 많은 reactive 코드에서는 효과가 크고, 순수 변환 코드, 테스트가 없는 코드, level-based 인프라에서는 작거나 해롭다.
5. **일반화된 프롬프트**: state를 "다음 반응을 바꾸는 과거의 기억"으로 정의하고, 그 기억이 어디에 흩어져 있는지, 표현할 수 있는 조합과 의도한 state의 차이, 잘못된 state에 이르는 event 순서를 근거로 요구하는 두 단계 프롬프트를 [5절](#5-일반화된-프롬프트)에 썼다. "leave alone"을 정식 결론으로 두었고, 대상 종류(앱 UI, CLI 도구, agent 절차 문서, 인프라, 데이터 파이프라인, 업무 프로세스)마다 state가 숨는 곳과 시험할 event를 따로 적었다.

## 1. 출처

### 1.1 문장이 덧붙은 순서

| 시각(UTC) | 누가 | 처음 보이는 부분 | 확인한 경로 | 수준 |
|---|---|---|---|---|
| 2026-10-31 15:24 | Steve Ruiz, tldraw 창업자 | `good prompt "find all of the implicit state machines in my app"` | [Era of Minds][eom], [Quickchat][qc], [goodprompts.bot][goodprompts]이 같은 [게시물][ruiz-x]을 인용 | 2차 |
| 2026-11-06 13:04 | Trevin Chow | 상태, invariant, transition table을 한 파일에 적고, 도달할 수 있는 잘못된 state를 근거와 함께 찾으라는 변형 | 검색 결과에 뜬 [게시물][trevin-x] 제목 일부 | 2차 |
| 2026-11-08 15:00 | Voxyz_ai | "Make the best decision that will elevate all three: ... (AX) always, without breaking anything." | [Era of Minds][eom]가 인용한 [게시물][voxyz-x] | 2차 |
| 2026-11-09 15:20 | Kent C. Dodds | "(there are probably a ton)" | 검색 결과에 뜬 [게시물][kcd-x] 제목 일부 | 2차 |

- X 게시물은 하나도 직접 열지 못했다. x.com은 HTTP 402를 돌려주었고, 제3자 중계 API로 가져오려는 시도는 이 세션의 권한 설정이 막았다.
- 시각은 게시물 ID에서 계산했다. X status ID의 상위 비트가 밀리초 시각이라는 형식을 썼다(추론). Era of Minds가 적은 Ruiz 게시 시각 "19:24 Dubai time"은 UTC 15:24와 맞는다.
- Kent C. Dodds 게시물에서 확인한 부분은 검색 결과 제목뿐이다. 원문 인용:
  > Listen to this guy. Try this prompt I slightly adjusted from some who I think got it from @steveruizok: Find all of the implicit state machines in my app (there are probably a ton). Make the best decision that will elevate all three: the user experience (UX), developer exp…

  제목이 잘려 있어, 조사 대상 프롬프트의 마지막 문장 "Also, make state machines explicit."이 이 게시물에 있는지는 확인하지 못했다. 다른 어떤 자료에서도 이 문장을 찾지 못했다.
- Era of Minds는 Ruiz 게시물을 "nine words"라고 했지만, 같은 글이 인용한 구절은 10단어다.

### 1.2 효과 주장과 근거

| 주장 | 누가 | 근거의 성격 | 수준 |
|---|---|---|---|
| 왜 쓰느냐는 질문에 "so that I can make them explicit, tends to find conflicts" | Steve Ruiz | 설명 없음 | 2차, 일화 ([Era of Minds][eom]) |
| 프롬프트 다음 릴리스의 성능 차트. recolor 500이 중앙값 1.57 ms에서 1.33 ms로 내려감 등 | Steve Ruiz | Ruiz는 "Guess which release came after this prompt"라고만 했고, 프롬프트 덕분이라고 말하지 않았다 | 2차, 일화 |
| "It works" | Tobi Lütke | 없음 | 2차, 일화 |
| 게임 코드에서 200개, opencode desktop PR 15개 merge와 250개 이전 중, 주말에 24개 제거 | Jamon Holmgren, Luke Parker, Joel Hooks | 개수만 | 2차, 일화 |
| 운영 코드에서 약 100개를 찾은 목록 | [Irys issue #1790][irys] | 이 issue에는 지금 `not-important`, `not-urgent` label이 붙어 있다 | 1차 |
| 버그 4개 | [gripsou issue #91][gripsou] | issue 제목 "Implicit state machines: four bugs and fragile spots" | 1차, 본문은 읽지 않음 |
| 저장소 6개에서 정답 목록 항목의 31%를 찾음 | [Stately][stately26] | 첫 문장만 쓴 프롬프트를 기준선으로 잰 자체 측정 | 1차, 자체 측정 |

Stately 측정의 원문은 이렇다. "The skill found 48% of the items, compared with 31% for the plain prompt “find all of the implicit state machines in my app,” and a blind judge preferred its answer in all six repos. It also uses about three times as many tokens." 같은 글이 한계도 적었다. "These are small samples (one to three runs per condition), the answer keys were built by agents from the maintainers’ diffs, and the judges were models, not people." 정답 목록은 maintainer가 실제로 고친 내용에서 만들었다. Stately는 비교 대상인 skill을 만든 회사다.

2차 자료 두 곳도 경고를 붙였다.

- [Era of Minds][eom]: "these are counts people reported, not audited numbers", "A model asked to “find all” of something will happily list two booleans that were always meant to be independent."
- [Quickchat][qc]: "The prompt works well as a survey", "An inventory is hard to act on", "Nothing checks what the agent claims." Quickchat은 [agenticfeed.io 글][agenticfeed]이 이 프롬프트가 운영 버그를 줄인다는 주장을 뒷받침하는 peer-reviewed 연구가 없다고 썼다고 전한다. 그 글은 HTTP 404여서 열지 못했다.

조사 대상 프롬프트에 가까운 지시가 실제로 어떤 변경을 낳는지 보여 주는 1차 기록이 하나 있다. [kody-hq/kody PR #5034][kody]는 본문에 `Requested by: kentcdodds`라고 적힌 Devin bot PR이고, 2026-11-09 06:02 UTC에 열려 06:44 UTC에 merge됐다. 파일 257개를 바꿨고 +8958/−2092 줄이며, 본문은 server lifecycle 약 40개와 UI 약 20개를 명시적 state machine으로 바꿨다고 적었다. 본문의 목표 문장은 이렇다. "Make every owned lifecycle in Kody an explicit, validated, agent-readable state machine so illegal transitions are unrepresentable or rejected, UI flows cannot double-submit or show stale state, and agents can read one generated reference instead of reverse-engineering scattered status checks." 이 PR이 위 프롬프트 그대로에서 나왔는지, merge 뒤에 결함이 줄었는지는 확인하지 못했다.

정리하면 원 프롬프트 전체를 잰 자료는 없다. 측정된 것은 첫 문장뿐이고, 그 결과는 "다 찾아 준다"는 소문과 거리가 있다.

## 2. 이론

### 2.1 finite state machine과 state

Jeff Erickson의 강의 노트는 finite state machine을 입력 alphabet Σ, state 집합 Q, transition function `δ : Q × Σ → Q`, 시작 state, 받아들이는 state 집합의 다섯 요소로 정의한다([Erickson 2018][erickson], 1차). 같은 노트에서 이 문서가 기대는 성질은 이것이다.

> Perhaps the single most important feature of DFAs is that they have no memory other than the current state. Once a DFA enters a particular state, all future transitions depend only on that state and future input symbols; past input symbols are simply forgotten.

노트는 이어서, 두 입력 x와 y가 같은 state에 이르면 어떤 뒤 입력 z를 붙여도 xz와 yz를 구분하지 못한다고 설명하고, 결과를 가르는 z를 distinguishing suffix라고 부른다.

여기서 실무 판별 기준이 나온다(추론). **같은 입력에 대한 반응이 과거에 따라 달라지면 그 대상에는 state가 있다.** 그 과거를 기억하는 곳이 여러 군데로 흩어져 있거나, 아무도 state라고 부르지 않는 곳(파일, 호출 순서, agent의 기억)에 있으면 implicit state machine 후보다.

Harel은 state transition의 일반형을 이렇게 적었다([Harel 1987][h87], 232쪽, 1차).

> A basic fragment of such a description is a *state transition*, which takes the general form “when event α occurs in state A, if condition C is true at the time, the system transfers to state B”.

같은 쪽에서 state diagram은 "simply directed graphs, with nodes denoting states, and arrows (labelled with the triggering events and guarding conditions) denoting transitions"라고 했다. condition C가 guard다. statecharts.dev는 guard 남용을 경고한다. "It should be noted that a guard is an if test, exactly the type of if tests that lead to problems and complexity in traditional event processing code. Heavy use of guards with complicated guard conditions should be avoided."([statecharts.dev guard][sc-guard], 1차)

### 2.2 implicit state machine

statecharts.dev는 이 개념을 "implied state machine"이라 부른다([benefit-explicit][sc-explicit], 1차).

> There’s no place in the code that you can point to and say “these are the different states” and “this is how the behaviour changes when this happens”.

> This is known as an *implied* state machine, where one has to read and understand the code in order to find out which states the code can be in, and how its behaviour is different in each of those states.

state가 숨는 곳으로 [Stately][stately26]는 "flags like `isLoading` and `isSubmitting`, status strings, nullable fields, and timers"를, [Quickchat][qc]은 여기에 "a status string or a database column, in a lifecycle phase, in the order calls must come in"을 든다(둘 다 1차).

범위 문제도 같은 사이트에 있다. "If you have an if (result == null) in your code, then your code has two states."([drawback-foreign-paradigm][sc-foreign], 1차) 이 정의대로면 거의 모든 조건문이 후보이므로, "find all"은 판별 기준 없이는 끝이 없다(추론).

"implicit state machine"이라는 말을 누가 처음 썼는지는 찾지 못했다.

### 2.3 state explosion과 statechart

Harel 1987은 평평한 state diagram의 한계를 이렇게 적었다(232~233쪽, 1차).

> However, it is also generally agreed that a complex system cannot be beneficially described in this naive fashion, because of the unmanageable, exponentially growing multitude of states, all of which have to be arranged in a ‘flat’ unstratified fashion, resulting in an unstructured, unrealistic, and chaotic state diagram.

> It must also solve the exponential blow-up problem by somehow relaxing the requirement that all combinations of states have to be represented explicitly.

그리고 statechart를 "statecharts = state-diagrams + depth + orthogonality + broadcast-communication"으로 요약했다(233쪽). Harel은 2009년 회고에서 hierarchy와 orthogonality가 표현력을 늘리지는 않는다고 덧붙였다. "these features do not add raw expressive power, and their value is reflected mainly in additional naturalness and convenience. However, they also (in general) provide great savings in size"([Harel 2009][h09], 1차)

statecharts.dev는 같은 문제를 곱셈으로 설명한다. "The number of states needed to represent all possible combinations of variables is the cartesian product of the sets of variables."([state explosion][sc-explosion], 1차) 해법으로는 서로 독립인 변수에 parallel state를, 특정 상황에서만 뜻이 있는 변수에 hierarchy를, 다른 변수에 기대는 변수에 guard를 든다.

여기서 두 가지가 따른다(추론).

- 흩어진 flag n개는 값 조합을 곱으로 만들고, 그중 의도한 state만 남기는 일이 명시적 state machine의 일이다.
- 서로 독립인 flag까지 enum 하나로 합치면 state 수가 오히려 곱으로 는다. "명시적으로 만든다"는 "전부 enum 하나로 합친다"가 아니다.

### 2.4 make illegal states unrepresentable과 typestate

- [Minsky 2011][minsky](1차, 코드만): Jane Street 블로그의 "Make illegal states unrepresentable" 절은 설명 없이 Before와 After 코드만 싣는다. Before는 `connection_state` 하나와 `option` field 여러 개를 한 record에 두고, After는 state마다 그 state에 필요한 data만 담은 record를 둔다. 글은 맥락을 보려면 강연 영상을 보라고 하는데, 영상은 보지 않았다.
- [Feldman 2016][feldman]: YouTube 페이지에서 제목 "Making Impossible States Impossible"만 확인했다. 강연 내용은 확인하지 못했다.
- [Kent C. Dodds 2018][kcd18](1차, Dodds의 견해): "Make impossible states impossible"을 David Khourshid의 React Rally 2017 강연에서 처음 들었고 Elm 공동체에서 흔한 말이지만 누가 먼저 했는지는 모른다고 썼다. 뜻은 "It means that you design APIs that make a clear distinction between the possible states of a component."
- [Hillel Wayne 2020][hw20](1차, 에세이): 유효한 값만 만들어 내는 "constructive" 표현과, 큰 집합에서 술어로 유효한 값을 고르는 "predicative" 표현을 나눈다. predicative 표현은 "act on a universe of possible states much bigger the set of valid states, leaving more room for your code to reach an illegal state"이지만, constructive 표현에도 비용이 있다. "The most elegant representations of problems don't take perturbations to those problems very well."
- [Strom과 Yemini 1986][typestate](1차, 초록): "Whereas the type of a data object determines the set of operations ever permitted on the object, typestate determines the subset of these operations which is permitted in a particular context." typestate 추적은 "detecting at compile-time syntactically legal but semantically undefined execution sequences"이며, 초기화 전 읽기와 해제 후 역참조를 예로 든다.

typestate의 질문 "이 state에서 어떤 동작이 허용되는가"는 코드 밖 대상에도 옮겨 쓸 수 있다(추론). CLI 도구라면 "이 명령을 지금 실행해도 되는가", 절차 문서라면 "이 단계를 지금 해도 되는가"가 된다.

### 2.5 safety, liveness, illegal state, unwanted state

Alpern과 Schneider는 property를 둘로 나눈다([Alpern과 Schneider 1985][as85], 1차). "Informally, a safety property stipulates that some ‘bad thing’ does not happen during execution." 초록은 liveness property가 "stipulate that ‘something good’ eventually happens during execution"이라고 말한다.

Hillel Wayne은 이것을 state 설계로 옮긴다([Hillel Wayne 2026][hw26], 1차, 에세이).

> An **illegal state** is a state we never want our system to be in. An **unwanted state** is a state we don't want to stay in. Many states that we wish were illegal are actually unwanted.

예로 일정이 겹친 예약(double booking)과 항공편 초과 예약을 든다. 외부 세계가 시스템을 unwanted state로 밀어 넣을 수 있고, 사용자가 일부러 그 state를 원할 수도 있으므로 unwanted state는 표현할 수 있어야 하고, 대신 감지해서 벗어날 길이 있어야 한다는 주장이다. "Illegal states correspond to violated invariants."

이 둘을 상태 버그에 대응시키면 이렇다(추론).

- 동시에 참이면 안 되는 flag 조합은 safety 위반이다. 표현에서 없앨 수 있다.
- 영원히 도는 spinner 같은 stuck state는 "언젠가 벗어난다"는 liveness 위반이다. 표현을 바꿔도 사라지지 않고, 나가는 transition을 만들어야 한다.
- unwanted state는 없애면 안 된다. 감지와 출구를 더한다.

### 2.6 명시적 state machine이 개선한다고 1차 자료가 말하는 것

- **큰 명세를 다룰 수 있게 한다**: Harel 1987 초록은 statechart가 "make even very large specifications manageable and comprehensible"이라고 한다.
- **읽는 데 드는 노력을 줄인다**: "When the number of distinct states grows, so does the conditional logic to keep the implicit state machine behaving the way it should. For developers, more and more mental effort is required"([benefit-explicit][sc-explicit]).
- **정의하지 않은 동작을 거부하고, 같은 event로 테스트하게 한다**: "The model documents the allowed behavior and rejects behavior you did not define."([XState 문서][xstate-why]) 같은 문서는 load, fail, retry를 보낸 뒤 loading으로 돌아오는지, idle에서 retry를 보내면 그대로인지 테스트하는 예를 든다.
- **빠진 중간 state를 드러낸다**: "the mere act of writing down these states and how they fit together helps to discover a lot of these waiting states"([all states explored][sc-all], 1차).
- **컴파일 시점에 잡는다**: typestate 초록(2.4).
- **버그 수**: statecharts.dev는 Ian Horrocks의 1999년 책을 인용해, statechart로 설계한 module의 system test 버그 수가 비교 module의 10~20%였다고 전한다([low bug count][sc-bugs]). 책은 열지 못했다(2차).

### 2.7 해가 되거나 과한 곳

| 경우 | 자료가 말하는 것 | 수준 |
|---|---|---|
| 값 하나짜리 state | "Do not add a state machine only to replace a value. A counter, an open menu and a single text field may be clearer as ordinary state. Use a machine when the rules between states are the important part of the problem."([XState 문서][xstate-why]) | 1차 |
| 작은 코드, 학습 비용 | 코드 줄이 느는 차이는 "most visible in smaller codebases, where one could argue that statecharts are overkill"([lines of code][sc-loc]). 개발자는 "forced to understand this new paradigm"([learn new technique][sc-learn]). | 1차 |
| transformational system | "For transformational systems (e.g., many kinds of data-processing systems) one really has to specify a transformation, or function, so that an input/output relation is usually sufficient."([Harel 1987][h87], 232쪽) | 1차 |
| 연속량 | hybrid automaton은 "partly continuous systems"와 "uncountable state spaces"를 다루려고 finite-state 개념을 넓힌 것이다([Henzinger 1996][henz]). finite state machine의 Q는 유한 집합이므로 연속 값 자체는 담지 못하고, 담을 수 있는 것은 문턱에서 바뀌는 mode다. | 1차, 결론은 추론 |
| level-based, open world | Kubernetes API 규약은 `phase` 패턴을 deprecated로 정했다. "The pattern of using `phase` is deprecated. Newer API types should use conditions instead. Phase was essentially a state-machine enumeration field, that contradicted system-design principles and hampered evolution, since adding new enum values breaks backward compatibility." 또 "conditions are observations and not, themselves, state machines, nor do we define comprehensive state machines for objects", "The system is level-based rather than edge-triggered, and should assume an Open World."([API conventions][k8s-api]) level-based 동작은 "enables robust behavior in the presence of missed intermediate state changes". Pod 문서도 phase가 "nor is it intended to be a comprehensive state machine"이라고 적는다([Pod lifecycle][k8s-pod]). | 1차 |
| unwanted state를 없앨 때 | 2.5의 Hillel Wayne 주장. 겹친 예약을 표현할 수 없게 만들면 일부러 겹쳐 잡는 사용자의 작업이 불가능해진다. | 1차, 에세이 |
| 요구가 자주 바뀌는 영역 | 2.4의 "The most elegant representations of problems don't take perturbations to those problems very well." | 1차, 에세이 |
| guard가 많은 machine | 2.1의 guard 경고 | 1차 |
| 성능 | zack_overflow가 "you can't do this all the time if you want to write performant code"라고 했다고 [AGI Hunt][agihunt-zack]가 전한다. | 2차, 일화 |
| 라이브러리 도입 | "You do not need a state machine library (like XState) to do this"([Stately 2019][stately19], 1차). Ruiz도 "You don't need a library to get majority benefits of the pattern."이라고 했다고 Era of Minds가 전한다(2차). | 1차, 2차 |

## 3. LLM 관점

### 3.1 찾은 것

1. **StateFlow**([Wu 외 2024][stateflow], COLM 2024, 1차): LLM의 작업 과정을 state machine으로 짜서, state와 transition이 "process grounding"을 맡고 각 state 안의 action이 "sub-task solving"을 맡게 했다. 동기는 이렇다. "it is still unrealistic to expect LLMs to always judge the status of current progress correctly. It is also almost impossible to reliably track these judgments". 결과는 "StateFlow achieves 13% and 28% higher success rates compared to ReAct in InterCode SQL and ALFWorld benchmark, with 5x and 3x less cost respectively"다. InterCode SQL ablation(GPT-3.5-Turbo)에서 Observe state를 빼면 성공률이 63.73%에서 57.83%로, Error state를 빼면 58.80%로 내려갔다. 한계는 둘이다. state와 transition의 구조를 사람이 미리 짜 두고 그 안에서 규칙이나 LLM 판단으로 transition을 고르는 framework이지, 프롬프트에 낱말을 넣은 실험이 아니다. 또 2024년 모델과 두 benchmark의 결과다.
2. **Anthropic, Building effective agents**([Anthropic][bea], 공식 문서, 1차): workflow는 "systems where LLMs and tools are orchestrated through predefined code paths"이고, "workflows offer predictability and consistency for well-defined tasks, whereas agents are the better option when flexibility and model-driven decision-making are needed at scale"이라고 한다. 또 "finding the simplest solution possible, and only increasing complexity when needed"를 권한다. 고객 사례에서 얻은 권고이고 수치는 없다. 글머리에 2024년 12월 이후 도구 환경이 많이 바뀌었다는 안내가 붙어 있다.
3. **Skill authoring best practices**([Anthropic][skills-bp], 공식 문서, 1차): 복잡한 작업에는 Claude가 복사해 체크하는 checklist를 주라고 하고, 예시에 "If verification fails, return to Step 2" 같은 되돌아가는 transition이 있다. "Clear steps prevent Claude from skipping critical validation."이라고 하고, validator 다음에 수정을 반복하는 feedback loop가 "greatly improves output quality"라고 한다. 수치는 없다. 같은 문서는 자유도를 작업에 맞추라고 하면서, 한 길밖에 없는 "Narrow bridge with cliffs on both sides"에는 정확한 지시를, 길이 많은 "Open field with no hazards"에는 일반 방향만 주라고 한다.
4. **Automata from Agent Traces**([Cho 외 2026][traces], NeurIPS 2026, 1차, 초록만): agent 실행 기록 전체를 FSM 하나로 압축했더니 7~43개 state로 작았고, FSM state를 맥락으로 쓰면 Agent Workflow Memory보다 다음 단계 예측이 나았으며, 실패 예측 AUROC가 최대 0.94였다. 초록은 "Behavioral topology thus appears shaped more by the deployment harness than by the LLM"이라고 결론짓는다. agent에게 state machine을 지시한 연구가 아니라 행동을 사후에 요약한 연구다.
5. **상태 버그 전용 지시의 측정**(1차, 자체 측정): Stately는 1.2의 31%와 48% 비교를 냈다. Quickchat은 상태 버그 종류별 검토 8개와 재현 검증기를 만들어, PR 34개에서 알려진 상태 버그 105개 중 85%를 찾았고 기본 검토는 71%였으며 비용은 같았다고 보고했다([Quickchat][qc]). 첫 판은 기본 검토에 졌고(45개 중 26개 대 36개), 나아진 이유로 모든 검토를 항상 돌리기, state를 읽고 쓰는 곳을 찾는 도구, "The instructions no longer accept a bare “nothing found”."를 든다. 모든 구성이 놓친 결함은 "absences", 즉 있어야 할 migration이나 정리 코드가 없는 경우였다. 판정 모델과 검토 모델이 같고 한 번씩만 돌렸다는 한계를 글이 직접 적었다.
6. **AX의 뜻**: Biilmann의 글 "Introducing AX"는 AX를 "the holistic experience AI agents will have as the user of a product or platform"으로 정의한다([Biilmann][ax], 1차). 원 프롬프트의 AX가 앱을 쓰는 agent인지 코드를 고치는 coding agent인지는 프롬프트가 정하지 않는다(추론). Kody PR은 뒤쪽으로 읽었다.

### 3.2 찾지 못한 것

- 프롬프트에 "state machine"이라는 틀을 말로 넣기만 해도 버그 탐지나 코드 수정이 나아지는지 비교한 연구나 공식 문서.
- UX·DX·AX 문장이나 마지막 문장이 결과를 바꾸는지 잰 자료.
- David Khourshid가 "state machine thinking"을 "secret prompt weapon"이라고 했다는 말은 Era of Minds가 옮긴 X 일화뿐이다(2차, 일화).

## 4. 평가

### 4.1 구절별

| 구절 | 잘하는 것 | 놓치는 것 |
|---|---|---|
| "Find all of the implicit state machines in my app" | 모델이 아는 개념의 이름을 불러, 줄 단위 검토가 놓치는 여러 줄의 조합으로 주의를 돌린다. Quickchat은 "A reviewer that reads a diff line by line approves this kind of bug"라고 했다. | 무엇을 셀지 기준이 없다. 2.2의 정의로는 null 검사 하나도 state 둘이다. 근거 요구가 없어 독립 flag까지 목록에 오르고(Era of Minds), 아무도 주장을 확인하지 않는다(Quickchat). 측정된 recall은 31%다(Stately). |
| "(there are probably a ton)" | "없다"고 답하고 멈추는 것은 막을 수 있다(추론). | 많이 찾으라는 기대를 심어 목록을 부풀릴 압력이 된다(추론, 시험한 자료 없음). Quickchat은 반대로 "없다"는 답에 무엇을 확인했는지 적게 해서 놓침을 줄였다. |
| "Make the best decision that will elevate all three: UX, DX, AX" | 코드 밖에서 피해를 보는 쪽을 보게 한다. 1차 자료의 버그 예시인 멈춘 spinner와 이중 결제는 사용자 피해다. | 셋을 어떻게 잴지, 서로 부딪치면 무엇을 앞세울지 없다. 명시적 state machine은 코드 줄과 학습 비용을 늘려 DX를 깎을 수 있다(2.7). AX가 누구인지 정하지 않는다(3.1). "best decision"이 그대로 두는 결정을 막지는 않지만 그 선택지를 말하지도 않는다. |
| "always" | 앞으로 계속 지킬 규칙이라는 뜻이면 새 implicit state machine이 생기는 것을 막는다. Era of Minds도 같은 규칙을 CLAUDE.md에 두라고 권한다(2차). | 위치 때문에 "늘 셋을 다 올려라"로도 읽힌다. 뜻이 둘이다(추론). |
| "without breaking anything" | 동작을 지키라는 목표를 준다. | 확인할 수단이 없다. Stately skill과 [2389 skill][isf2389]은 바꾸기 전에 현재 동작을 테스트로 고정한다. 잘못된 state를 닫는 것 자체가 동작 변경이다. Stately의 upload 예에서는 URL 없는 응답이 stuck 대신 failed로 간다. 이 구절과 버그 수정이 서로 부딪친다(추론). |
| "Also, make state machines explicit." | 목록에서 멈추지 않고 고치게 한다. Quickchat은 목록만으로는 행동하기 어렵다고 했고, Irys의 약 100개 목록은 우선순위 낮음 label을 달고 열려 있다. | 모든 후보를 바꾸라는 허가로 읽힌다. 2.7의 그대로 둘 경우를 무시한다. 한 번에 바꾸면 범위가 커진다. Kody PR은 파일 257개를 42분 만에 merge했다. Era of Minds와 2389 skill은 목록을 먼저 받고 하나씩 고치라고 한다. |

### 4.2 효과가 있을 대상과 없을 대상

효과가 클 대상(추론, 괄호는 근거):

- event에 반응하는 reactive 부분: UI, 비동기 요청, webhook, job lifecycle, 결제, 인증 흐름(Harel 1987의 reactive system 정의, Stately와 Quickchat의 예).
- lifecycle 하나를 flag, nullable field, status 문자열 여럿이 나눠 들고 있는 코드(2.2, 2.3).
- 같은 event가 두 번, 늦게, 순서 없이 오는 환경. Stripe 문서는 "Webhook endpoints might occasionally receive the same event more than once"와 "Stripe doesn’t guarantee the delivery of events in the order that they’re generated"라고 적는다([Stripe][stripe], 1차).
- 테스트가 있어 동작 보존을 확인할 수 있는 코드.

효과가 작거나 해로울 대상:

- 입력을 출력으로 바꾸기만 하는 코드(Harel 1987).
- 연속량이 핵심인 코드(Henzinger 1996).
- 관찰한 상태를 목표 상태로 맞추는 level-based reconciler(Kubernetes).
- 겹친 예약처럼 unwanted state가 업무에 필요한 영역(Hillel Wayne 2026).
- 작은 코드베이스와 값 하나짜리 state(XState 문서, statecharts.dev).
- 테스트가 없는 코드. 마지막 문장이 넓은 변경을 허가하는데 확인 수단이 없다(추론).
- 성능이 중요한 hot path(일화).

## 5. 일반화된 프롬프트

근본 개념에서 가져온 것은 넷이다.

1. **state 판별**: 같은 입력에 대한 반응이 과거에 따라 달라지는가(2.1, Erickson). 이 기준은 코드든 문서든 업무 절차든 똑같이 쓸 수 있다.
2. **조합 세기**: 기억을 나눠 든 곳들의 값 조합과 의도한 state 수를 비교한다(2.3, Harel, statecharts.dev).
3. **잘못된 state의 분류**: illegal, unwanted, stuck을 나눈다. 고치는 방법이 각각 다르다(2.5, Alpern과 Schneider, Hillel Wayne).
4. **표현 고르기**: 표현에서 없애기, transition을 한곳으로 모으기, guard나 compare-and-set, 관찰 기반 조정, 그대로 두기 중에서 해를 없애는 가장 가벼운 것을 고른다(2.4, 2.7).

아래 프롬프트는 영어로 썼다. `Target:`과 `Kind:` 줄을 채우고, "Target-specific checks"에서 해당하지 않는 종류는 지워서 쓴다. Phase 1만 먼저 돌리고 보고서를 읽은 다음 Phase 2를 시키는 것을 전제로 했다.

```text
Find the implicit state machines in the target below, then decide for each one whether to leave it alone, document it, or make it explicit.

Target: <repository path, document, system, or process>
Kind: <app UI | CLI tool | agent procedure document | infrastructure | data pipeline | business process>

Work in two phases. Phase 1 changes nothing. Phase 2 starts only for the items I pick from your Phase 1 report.

## Definitions

- State: what the target remembers about the past that changes how it responds next. Two histories are the same state if every possible future input gets the same response after either one. They are different states if some future input gets a different response.
- Event: anything that can change the state: a user action, a command, a message, a timer, a tool result, a failure, a retry, a human decision.
- Transition: "when event E arrives in state A and guard G holds, the target moves to state B and performs action X."
- Implicit state machine: states and transitions that the target enforces but that nobody wrote down in one place. Its state is split across several holders, or kept in a holder nobody treats as state.
- Illegal state: must never occur.
- Unwanted state: may legitimately occur, because the outside world or a user causes it, but must be detected and left.
- Stuck state: reachable, and no event leads out of it.

## Phase 1: find (read only)

Look for places where the same event gets a different response depending on history. For each one, find every holder of that history: booleans, nullable or optional fields, status strings and columns, counters, timers, files and directories, lock files, environment variables, the order of calls, and, for a procedure an agent follows, which steps the agent believes it has done.

Do not report these as candidates. List them under "left alone" with a one-line reason:
- a single value with no rules between its values, such as a counter, a toggle, or one text field
- a pure transformation whose output depends only on its input
- a continuous quantity, unless behavior switches at a threshold
- values that are truly independent, where every combination is meaningful
- a reconciler that reads observed conditions and drives toward a declared goal, unless some code assumes it saw every intermediate change

For each remaining candidate, report:
1. Holders: each place that keeps part of the state, with file and line, or section and step.
2. The intended states and a transition table with the columns: from, event, guard, to, location.
3. Representable combinations: the product of the holders' values, next to the number of intended states. Name the combinations that have no intended meaning.
4. Reachability: for each illegal, unwanted, or stuck state you claim, the exact sequence of events from an entry point that reaches it, with a location for every step and the step that acts without checking. If you cannot build the sequence, label the claim "not shown reachable".
5. Missing handling: events that can arrive twice, late, out of order, or during another transition, and exits that skip cleanup. Say which of these the target's environment can actually produce and where you learned that.
6. Impact on each party that depends on the target: users, maintainers, operators, and agents that read or drive it. Write "none" where there is none.
7. Recommendation, exactly one of:
   - leave alone
   - document only: write the transition table next to the code or procedure
   - make the meaningless combinations unrepresentable, for example one tagged value instead of several flags
   - route every transition through one function or table that rejects transitions not listed
   - add a guard or a compare-and-set where the representation cannot change, such as stored data or an external system
   - keep an unwanted state representable and add detection and a way out
   Prefer the option that removes the harm with the least new machinery. Do not add a state machine library unless the target needs nested or parallel states. State the cost: code added, concepts a maintainer must learn, contracts touched, performance.

End every lead as exactly one of: finding, question for me, cleared (cite the line or step that settles it), or not checked. "Another layer prevents it" and "a retry recovers" do not clear a lead unless you cite the code or step that guarantees it. If you report nothing for an area, list what you checked there.

Rank findings by consequence. Report only what the evidence supports. A short list of reachable problems is more useful than a long inventory.

## Phase 2: change (only the items I pick)

For each picked item, as its own change:
1. Record the current behavior first: tests for code, or a worked run for a document or process. Keep that record separate from the change.
2. Apply the recommendation.
3. Keep external contracts: stored values, API and wire shapes, CLI flags, exit codes and output formats, file formats, and step names that other documents refer to. If a contract must change, stop and ask me.
4. List every behavior change. Closing an illegal or stuck state is a behavior change, so name it as one.
5. Show the transitions the new form accepts and the test or run that covers each, including one for every bad state you closed.

## Target-specific checks

App UI
- Holders: loading and submitting flags, nullable data and error fields, a disabled button used as the only guard, handles of in-flight requests.
- Events to try: double click or double submit, a response to an older request arriving after a newer one, navigation or unmount during a request, an early return or exception between setting and clearing a busy flag.
- Usual fix: one status value per flow, with each piece of data attached to the states that need it.

CLI tool
- Holders: files the tool writes between runs (locks, caches, partial outputs, temporary directories, generated config), environment variables, the exit code a caller reads.
- Events to try: interruption at each write, running the same command twice, two runs at once, running a command before the command it depends on.
- Skip a single invocation that only maps input to output.
- Usual fix: write to a temporary path and rename it, keep progress in one place the tool reads at start, make reruns idempotent, reject an out-of-order command with a message that names the missing step.

Agent procedure document (a skill, runbook, or prompt that an agent follows)
- Holders: which steps the agent has done, which checks passed, files the procedure writes, version control state, answers the user gave earlier. Most of these exist only in the agent's context.
- Signs: the condition for a step written far from the step, a loop with no exit condition or attempt limit, a step that assumes an earlier step ran, no stated end for failure or for "the user declined", two sections that decide the same thing.
- Events to try: the user declines or changes the request midway, a tool or script fails, the session resumes after the context was compacted, the procedure starts a second time on the same work.
- Usual fix: numbered steps with an entry condition and an exit condition each, a checklist the agent copies and ticks, an explicit "if this check fails, go back to step N", and a stated set of end states. A rule that must never be broken belongs in a script or hook that enforces it, because prose cannot make a state unrepresentable.
- Leave alone: open-ended steps where many approaches are valid. Forcing them into states removes judgment the task needs.

Infrastructure
- Holders: resource status fields, tags or labels used as markers, lock records, the order of steps in deploy scripts, versions of DNS records or config.
- First decide whether each controller is level-based (reads the current observed state and drives toward the declared state) or edge-based (reacts to each change it sees). Edge-based code that assumes it saw every change is where to look.
- Events to try: a step that acts on a check made long before, two actors applying different versions, a retry of a step that is not idempotent, cleanup that deletes something another actor still uses.
- Usual fix: compare-and-set on a version, idempotent steps, and conditions that report observations rather than one phase field that clients must interpret.

Data pipeline
- The transformation itself is usually not a state machine. Look at the lifecycle around it: per-run or per-partition status, retries, backfills, partially written outputs, "processed" markers, watermarks.
- Events to try: a task that fails after writing part of its output, the same run executed twice, a late or duplicate input batch, a backfill running next to the scheduled run.
- Usual fix: use the orchestrator's task states instead of side markers, and make each write idempotent or atomic per partition.

Business process
- Holders: status fields in tickets or records, spreadsheet columns, approval emails, what each person remembers.
- Events to try: an approval that arrives after a cancellation, one step done by two people, a request changed after it was approved, an outside party that never answers.
- Many states that look illegal are unwanted, such as overbooking or a request waiting on someone who left. Keep them representable and give each an owner, a check, and a deadline to leave it.
- Usual fix: one status field with its allowed transitions written next to it, end states for success and for failure, and a timeout path for every waiting state.
```

### 5.1 프롬프트 각 부분이 기대는 자료

| 프롬프트 부분 | 기대는 주장 | 자료 | 수준 |
|---|---|---|---|
| 두 단계, Phase 1은 읽기만 | 목록을 먼저 받고 하나씩 고친다. 찾기, 검토, 검사는 코드를 바꾸지 않고 "make explicit" 요청만 바꾼다. | [Era of Minds][eom], [2389 skill][isf2389], [Stately][stately26] | 2차, 1차 |
| State 정의 | DFA는 현재 state 말고 기억이 없고, 같은 state에 이른 두 입력은 뒤에 무엇이 와도 구분되지 않는다. | [Erickson][erickson] | 1차 |
| Event, transition, guard 정의 | "when event α occurs in state A, if condition C is true at the time, the system transfers to state B" | [Harel 1987][h87] | 1차 |
| Implicit state machine 정의 | 한곳에서 가리킬 수 없는 state와 transition | [benefit-explicit][sc-explicit] | 1차 |
| Illegal과 unwanted 구분 | unwanted state는 표현할 수 있어야 하고 감지해서 벗어나야 한다. | [Hillel Wayne 2026][hw26] | 1차, 에세이 |
| Stuck state | Stately와 Quickchat의 상태 버그 분류에 있다. liveness 위반으로 본 것은 이 문서의 해석이다. | [Stately][stately26], [Quickchat][qc], [Alpern과 Schneider][as85] | 1차, 대응은 추론 |
| 판별 기준 "same event, different response" | 2.1의 판별 기준 | [Erickson][erickson] | 추론 |
| holder 목록 | flag, status 문자열, nullable field, timer, database column, lifecycle phase, 호출 순서. 파일, 환경 변수, agent의 기억은 이 문서가 더했다. | [Stately][stately26], [Quickchat][qc] | 1차, 일부 추론 |
| 제외 목록 | 값 하나, transformation, 연속량, 독립 변수, level-based reconciler | [XState 문서][xstate-why], [Harel 1987][h87], [Henzinger][henz], [state explosion][sc-explosion], [K8s API conventions][k8s-api] | 1차, 연속량 결론은 추론 |
| transition table에 위치 표시 | skill이 후보마다 `path:line`과 transition table을 낸다. | [Stately][stately26] | 1차 |
| 표현할 수 있는 조합 세기 | 조합 수는 변수 집합의 Cartesian product다. | [state explosion][sc-explosion], [Harel 1987][h87] | 1차 |
| 도달 순서 요구 | finding은 진입점부터 줄마다 위치를 단 순서를 내고, 검증기가 그 순서를 재현한다. | [Quickchat][qc], [Stately][stately26] | 1차 |
| 두 번, 늦게, 순서 없이 오는 event | webhook 중복과 순서 미보장. 상태 버그 분류의 event order와 stale copy. | [Stripe][stripe], [Quickchat][qc] | 1차 |
| 환경이 실제로 만드는 event만 | "find all"은 독립 flag까지 목록에 올린다. | [Era of Minds][eom] | 2차, 적용은 추론 |
| 이해관계자별 영향 | 원 프롬프트의 UX, DX, AX를 운영자까지 넓혔다. AX 정의 | [Biilmann][ax] | 1차, 확장은 추론 |
| 권고 선택지 | 그대로 두기(XState 문서, 2389 skill), 표현에서 없애기(Minsky, Hillel 2020), transition을 한곳으로 모으기(XState 문서, Stately 2019), guard와 compare-and-set(Kody PR의 SQL guard, K8s), unwanted state 유지(Hillel 2026) | 각 링크 | 1차 |
| 가장 가벼운 수단, 라이브러리 자제, 비용 명시 | 라이브러리 없이도 된다. 가장 단순한 해법부터. statechart는 코드 줄과 학습 비용을 늘린다. | [Stately 2019][stately19], [Anthropic][bea], [lines of code][sc-loc], [learn new technique][sc-learn] | 1차 |
| lead마다 네 결말 중 하나, "다른 층이 막는다"는 해소 사유가 아님 | "Every lead has to end up as a finding, a question, cleared, or not checked, and “the UI prevents it” or “a retry recovers” isn’t a valid reason to clear one." | [Stately][stately26] | 1차 |
| "없다"면 확인한 것을 적기 | "The instructions no longer accept a bare “nothing found”." | [Quickchat][qc] | 1차 |
| 긴 목록보다 짧은 목록 | 목록은 행동하기 어렵다. 약 100개 목록 issue에 우선순위 낮음 label | [Quickchat][qc], [Irys][irys] | 1차, 결론은 추론 |
| Phase 2의 동작 고정과 계약 유지 | 현재 동작 테스트 먼저, 저장값과 API 계약 유지 | [Stately][stately26], [2389 skill][isf2389], [Kody PR][kody] | 1차 |
| 동작 변경 목록 | upload 예에서 URL 없는 응답이 failed로 가도록 바뀐다. | [Stately][stately26] | 1차, 일반화는 추론 |
| transition마다 테스트 | 같은 event로 허용된 transition과 무시되는 event를 테스트한다. | [XState 문서][xstate-why] | 1차 |

### 5.2 대상 종류별로 판별 기준이 달라지는 부분

| 종류 | 달라지는 점 | 자료 | 수준 |
|---|---|---|---|
| 앱 UI | 1차 자료의 예가 거의 다 여기 있다. Kody PR은 늦게 온 응답을 "stale-response fencing"으로, 이중 제출을 "single-flight"로 다뤘다. | [Stately][stately26], [Quickchat][qc], [XState 문서][xstate-why], [Kody PR][kody] | 1차 |
| CLI 도구 | state가 실행과 실행 사이의 파일에 숨는다. 순서가 틀린 명령은 typestate의 "syntactically legal but semantically undefined execution sequences"에 해당한다. 입력을 출력으로만 바꾸는 한 번의 실행은 transformational system이라 제외한다. 임시 경로에 쓰고 이름 바꾸기 같은 수단은 이 문서의 제안이다. | [typestate][typestate], [Harel 1987][h87] | 1차, 수단은 추론 |
| agent 절차 문서 | 기억의 대부분이 agent의 context에 있다. checklist, "return to Step 2" 같은 되돌림, feedback loop는 공식 권고다. LLM이 진행 상태를 늘 바르게 판단하리라 기대하기 어렵다는 것은 StateFlow의 동기다. lead마다 결말을 정하는 Stately skill 자체가 절차 문서 안의 명시적 state machine이다. 자유도가 높은 단계는 그대로 둔다. 산문은 state를 표현 불가능하게 만들 수 없으므로 꼭 지킬 규칙은 script나 hook으로 옮긴다는 것은 이 문서의 추론이다. | [Skill best practices][skills-bp], [StateFlow][stateflow], [Stately][stately26] | 1차, 일부 추론 |
| 인프라 | 먼저 level-based인지 edge-based인지 가른다. Kubernetes API 규약은 새 API에서 phase enum 대신 관찰 결과인 condition을 쓰라고 한다. 오래전 검사로 행동하는 check-then-act는 2025년 AWS DynamoDB 장애 원인의 한 부분이었다. "The check that was made at the start of the plan application process, which ensures that the plan is newer than the previously applied plan, was stale by this time due to the unusually high delays in Enactor processing" | [K8s API conventions][k8s-api], [Pod lifecycle][k8s-pod], [AWS][aws] | 1차 |
| 데이터 파이프라인 | 변환 자체는 transformational system이다. state는 실행과 partition의 lifecycle에 있다. Airflow는 task instance state를 none, scheduled, queued, running, success, failed, up_for_retry 등으로 이미 명시한다. | [Harel 1987][h87], [Airflow][airflow] | 1차, 적용은 추론 |
| 업무 프로세스 | 겉보기의 illegal state 상당수가 unwanted state다. 자동화한다면 Amazon States Language처럼 state, transition, 종료 state(Succeed, Fail), Retry와 Catch를 명시하는 형식이 있다. holder 목록과 시험할 event는 이 문서의 제안이다. | [Hillel Wayne 2026][hw26], [Amazon States Language][asl] | 1차, 일부 추론 |

## 확인하지 못한 것

- Steve Ruiz, Voxyz_ai, Kent C. Dodds, Trevin Chow, Tobi Lütke, Jamon Holmgren, Luke Parker, Garrett Petersen, Joel Hooks, Garry Tan, David Khourshid, zack_overflow의 X 게시물 원문. 모두 2차 자료나 검색 결과 제목으로만 봤다.
- 조사 대상 프롬프트의 마지막 문장 "Also, make state machines explicit."의 출처.
- 원 프롬프트 전체, 또는 UX·DX·AX 문장이 결과를 바꾸는지 잰 자료. 측정은 첫 문장 판뿐이다.
- Kody PR #5034가 이 프롬프트 그대로에서 나왔는지, merge 뒤 결함 추이.
- Ruiz가 올린 성능 차트와 프롬프트 사이의 인과.
- [agenticfeed.io 글][agenticfeed]: HTTP 404.
- Richard Feldman 강연 "Making Impossible States Impossible"의 내용: 영상만 있고 대본을 열지 못했다.
- Yaron Minsky가 "Make illegal states unrepresentable"을 설명한 산문: 블로그에는 코드만 있고 설명은 강연 영상에 있다.
- Harel 1987 원문 중 이 문서에 인용한 231~234쪽 밖의 내용과 Strom과 Yemini 논문 본문. typestate는 초록만 읽었다.
- Ian Horrocks의 1999년 책에 있다는 버그 10~20% 수치.
- Automata from Agent Traces는 초록만 읽었다.
- "implicit state machine"이라는 말을 처음 쓴 사람.
- StateFlow 결과가 지금 모델에서도 재현되는지.
- Biilmann의 AX 글이 쓰인 날짜. 글 페이지에 날짜가 없다.

## 참고 자료

### 출처와 일화

- [ruiz-x] Steve Ruiz, X 게시물, 2026-10-31. 직접 열지 못함.
- [voxyz-x] Voxyz_ai, X 게시물, 2026-11-08. 직접 열지 못함.
- [kcd-x] Kent C. Dodds, X 게시물, 2026-11-09. 직접 열지 못함.
- [trevin-x] Trevin Chow, X 게시물, 2026-11-06. 직접 열지 못함.
- [eom] Era of Minds, "Implicit state machines prompt: what "find all of the implicit state machines in my app" does, and how to run it". X 수치는 2026-11-09 기준.
- [qc] Mateusz Jakubczak, "Implicit state machines hide bugs that line-by-line review approves", Quickchat AI, 2026-11-16.
- [stately26] Stately, "Find the state machines hiding in your code", 2026-11-23.
- [kody] kody-hq/kody PR #5034, "feat: make implicit state machines explicit across worker, UI, and desktop", 2026-11-09.
- [irys] Irys-xyz/irys issue #1790, "Implicit state machines in production code: survey and refactor candidates", 2026-11-06.
- [gripsou] TagCopperLight/gripsou issue #91, "Implicit state machines: four bugs and fragile spots", 2026-11-12.
- [goodprompts] goodprompts.bot, "Find implicit state machines (coding agent prompt)".
- [agihunt-zack] AGI Hunt, zack_overflow 게시물 요약, 2026-11-30.
- [isf2389] 2389-research/implicit-state-machine-finder README, 2026-11-17 생성.
- [agenticfeed] agenticfeed.io, "A one-line prompt that finds hidden state machines in code". HTTP 404.

### 이론

- [h87] David Harel, "Statecharts: A visual formalism for complex systems", *Science of Computer Programming* 8(3), 231~274쪽, 1987. doi:10.1016/0167-6423(87)90035-9. 읽은 사본은 링크의 PDF.
- [h09] David Harel, "Statecharts in the Making: A Personal Account", *Communications of the ACM* 52(3), 67~75쪽, 2009. doi:10.1145/1467247.1467274. 읽은 사본은 링크의 Weizmann PDF.
- [erickson] Jeff Erickson, *Models of Computation*, Lecture 3 "Finite-State Machines", 2018, CC BY-NC-SA 4.0.
- [typestate] Robert E. Strom, Shaula Yemini, "Typestate: A programming language concept for enhancing software reliability", *IEEE Transactions on Software Engineering* SE-12(1), 157~171쪽, 1986. doi:10.1109/TSE.1986.6312929. 초록은 IBM Research 페이지에서 읽음.
- [as85] Bowen Alpern, Fred B. Schneider, "Defining Liveness", *Information Processing Letters* 21, 181~185쪽, 1985.
- [henz] Thomas A. Henzinger, "The theory of hybrid automata", *LICS 1996*, 278~292쪽. doi:10.1109/LICS.1996.561342. 초록은 LICS archive에서 읽음.
- [minsky] Yaron Minsky, "Effective ML Revisited", Jane Street blog, 2011-03-09.
- [feldman] Richard Feldman, "Making Impossible States Impossible", elm-conf 2016, YouTube. 내용 확인 못함.
- [kcd18] Kent C. Dodds, "Make Impossible States Impossible", 2018-09-10.
- [hw20] Hillel Wayne, "Making Illegal States Unrepresentable", 2020-04-17.
- [hw26] Hillel Wayne, "Illegal vs Unwanted States", 2026-04-28.
- statecharts.dev: [sc-explicit] benefit-explicit, [sc-explosion] state-machine-state-explosion, [sc-all] benefit-all-states-explored, [sc-bugs] benefit-low-bug-count, [sc-loc] drawback-lines-of-code, [sc-learn] drawback-learn-new-technique, [sc-foreign] drawback-foreign-paradigm, [sc-guard] glossary guard.
- [xstate-why] Stately, XState v6 문서 "Why state machines?".
- [stately19] Stately, "No, disabling a button is not app logic", 2019-11-13.
- [k8s-api] Kubernetes community, "API Conventions".
- [k8s-pod] Kubernetes 문서, "Pod Lifecycle".
- [asl] Amazon States Language 명세.
- [airflow] Apache Airflow 3.4.0 문서, "Tasks".
- [stripe] Stripe 문서, "Receive Stripe events in your webhook endpoint".
- [aws] AWS, "Summary of the Amazon DynamoDB Service Disruption in the Northern Virginia (US-EAST-1) Region", 2025-10-19~20 장애.

### LLM

- [stateflow] Yiran Wu, Tianwei Yue, Shaokun Zhang, Chi Wang, Qingyun Wu, "StateFlow: Enhancing LLM Task-Solving through State-Driven Workflows", COLM 2024, arXiv:2403.11322v5.
- [bea] Anthropic, "Building effective AI agents", 2024-12, 이후 안내문 추가.
- [skills-bp] Anthropic, "Skill authoring best practices".
- [traces] Seonglae Cho 외, "Automata from Agent Traces: Failure and Next-Step Prediction", NeurIPS 2026, arXiv:2608.23670v2.
- [ax] Mathias Biilmann, "Introducing AX: Why Agent Experience Matters".

[ruiz-x]: https://x.com/steveruizok/status/2116552016218710389
[voxyz-x]: https://x.com/Voxyz_ai/status/2119444845890617507
[kcd-x]: https://x.com/kentcdodds/status/2119812466037428392
[trevin-x]: https://x.com/trevin/status/2118690987153186845
[eom]: https://eraofminds.com/blog/implicit-state-machines-prompt/
[qc]: https://quickchat.ai/post/implicit-state-machines-hide-bugs-that-line-by-line-review-approves
[stately26]: https://stately.ai/blog/2026-11-23-stately-skill
[kody]: https://github.com/kody-hq/kody/pull/5034
[irys]: https://github.com/Irys-xyz/irys/issues/1790
[gripsou]: https://github.com/TagCopperLight/gripsou/issues/91
[goodprompts]: https://www.goodprompts.bot/prompts/find-state-machines
[agihunt-zack]: https://agihunt.info/en/p/1a22b11eba56d834747e2a3de0c
[isf2389]: https://github.com/2389-research/implicit-state-machine-finder
[agenticfeed]: https://agenticfeed.io/one-line-prompt-finds-implicit-state-machines/
[h87]: https://www.state-machine.com/doc/Harel87.pdf
[h09]: https://www.weizmann.ac.il/math/harel/sites/math.harel/files/users/user56/Statecharts.History.CACM_.pdf
[erickson]: https://jeffe.cs.illinois.edu/teaching/algorithms/models/03-automata.pdf
[typestate]: https://research.ibm.com/publications/typestate-a-programming-language-concept-for-enhancing-software-reliability
[as85]: https://www.cs.cornell.edu/fbs/publications/DefLiveness.pdf
[henz]: https://lics.siglog.org/archive/1996/Henzinger-Thetheoryofhybridau.html
[minsky]: https://blog.janestreet.com/effective-ml-revisited/
[feldman]: https://www.youtube.com/watch?v=IcgmSRJHu_8
[kcd18]: https://kentcdodds.com/blog/make-impossible-states-impossible
[hw20]: https://buttondown.com/hillelwayne/archive/making-illegal-states-unrepresentable/
[hw26]: https://buttondown.com/hillelwayne/archive/illegal-vs-unwanted-states/
[sc-explicit]: https://statecharts.dev/benefit-explicit.html
[sc-explosion]: https://statecharts.dev/state-machine-state-explosion.html
[sc-all]: https://statecharts.dev/benefit-all-states-explored.html
[sc-bugs]: https://statecharts.dev/benefit-low-bug-count.html
[sc-loc]: https://statecharts.dev/drawback-lines-of-code.html
[sc-learn]: https://statecharts.dev/drawback-learn-new-technique.html
[sc-foreign]: https://statecharts.dev/drawback-foreign-paradigm.html
[sc-guard]: https://statecharts.dev/glossary/guard.html
[xstate-why]: https://stately.ai/docs/xstate/v6/why-state-machines
[stately19]: https://stately.ai/blog/2019-11-13-no-disabling-a-button-is-not-app-logic
[k8s-api]: https://github.com/kubernetes/community/blob/master/contributors/devel/sig-architecture/api-conventions.md
[k8s-pod]: https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/
[asl]: https://states-language.net/spec.html
[airflow]: https://airflow.apache.org/docs/apache-airflow/stable/core-concepts/tasks.html
[stripe]: https://docs.stripe.com/webhooks
[aws]: https://aws.amazon.com/message/101925/
[stateflow]: https://arxiv.org/abs/2403.11322
[bea]: https://www.anthropic.com/engineering/building-effective-agents
[skills-bp]: https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices
[traces]: https://arxiv.org/abs/2608.23670
[ax]: https://biilmann.blog/articles/introducing-ax/
