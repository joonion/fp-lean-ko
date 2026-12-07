module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "들어가며" =>
%%%
file := "Introduction"
tag := "Functional-Programming-in-Lean--Introduction"
htmlSplit := .never
number := false
%%%

Lean은 의존 타입 이론을 바탕으로 한 대화형 정리 증명기다.
처음에는 Microsoft Research에서 개발했고, 지금은 [Lean FRO](https://lean-fro.org)에서 개발한다.
의존 타입 이론은 프로그램과 증명을 한데 아우른다. 그래서 Lean은 프로그래밍 언어이기도 하다.
Lean을 설계할 때는 두 역할을 모두 중요하게 여겼다. 범용 프로그래밍 언어로 쓰기에 적합하도록 설계했으며, Lean 자체도 Lean으로 구현했다.
이 책에서는 Lean으로 프로그램을 작성하는 방법을 다룬다.

프로그래밍 언어로서 Lean은 의존 타입을 갖춘 엄격하고 순수한 함수형 언어다.
Lean 프로그래밍을 배운다는 것은 상당 부분 이런 특성이 각각 프로그램을 짜는 방식에 어떤 영향을 주는지 이해하고, 함수형 프로그래머처럼 생각하는 법을 익히는 일이다.
*엄격성*(strictness)은 Lean의 함수 호출이 대다수 언어에서와 마찬가지로 함수 본문을 실행하기 전에 인수를 모두 계산한다는 뜻이다.
*순수성*(purity)은 메모리의 특정 위치에 저장한 값을 바꾸거나 이메일을 보내거나 파일을 삭제하는 등의 *부수 효과*(side effect)가 프로그램의 타입에 드러나야만 그런 효과를 일으킬 수 있다는 뜻이다.
Lean에서 함수는 다른 값과 마찬가지로 일급 값이며, 프로그램의 실행 방식은 수학식을 평가하는 방식에서 착안했다. 이런 의미에서 Lean은 *함수형 프로그래밍*(functional programming) 언어다.
Lean에서 가장 독특한 특징은 *의존 타입*(dependent type)이다. 타입도 언어에서 일급 값으로 다루므로 타입 안에 프로그램을 담을 수 있고, 프로그램으로 타입을 계산할 수도 있다.

이 책은 Lean을 배우고 싶은 프로그래머를 위해 썼다. 함수형 프로그래밍 언어를 써 본 경험은 없어도 좋다.
Haskell, OCaml, F# 같은 함수형 언어에 익숙할 필요도 없다.
다만 반복문, 함수, 자료구조처럼 대다수 프로그래밍 언어에서 공통으로 쓰는 개념은 알고 있다고 가정한다.
함수형 프로그래밍을 처음 배우는 독자에게는 적합하지만, 프로그래밍 자체를 처음 배우는 독자에게는 적합하지 않다.

Lean을 증명 보조기로 쓰는 수학자도 언젠가는 자신에게 필요한 증명 자동화 도구를 직접 작성할 일이 생길 것이다.
이 책은 그런 독자를 위해서도 썼다.
증명 자동화 도구는 정교해질수록 함수형 언어로 작성한 프로그램과 비슷해지는데, 현업 수학자들은 대개 Python이나 Mathematica 같은 언어로 프로그래밍을 배운다.
이 책이 그 간극을 메워, 더 많은 수학자가 이해하기 쉽고 유지 보수하기 좋은 증명 자동화 도구를 작성하는 데 도움이 되기를 바란다.

이 책은 처음부터 끝까지 순서대로 읽도록 구성했다.
개념을 하나씩 소개하고, 뒤에 나오는 절에서는 독자가 앞 절의 내용을 알고 있다고 가정한다.
앞에서 간략하게 언급한 주제를 뒤에 가서 한 장에서 깊이 다루기도 한다.
일부 절에는 연습문제가 있다. 해당 절의 내용을 확실히 익히려면 직접 풀어 보는 것이 좋다.
책을 읽으면서 Lean을 직접 탐구하고 배운 내용을 활용할 새로운 방법을 찾아보는 것도 도움이 된다.

# Lean 설치
%%%
tag := "getting-lean"
%%%

Lean으로 프로그램을 작성하고 실행하려면 먼저 자신의 컴퓨터에 Lean을 설치해야 한다.
Lean을 사용할 때는 다음 도구를 쓴다.

 * {lit}`elan`은 {lit}`rustup`이나 {lit}`ghcup`처럼 Lean 컴파일러 *도구 모음*(toolchain)을 관리한다.
 * {lit}`lake`는 {lit}`cargo`, {lit}`make`, Gradle처럼 Lean 패키지와 그 의존성을 빌드한다.
 * {lit}`lean`은 각 Lean 파일의 타입을 검사하고 파일을 컴파일한다. 또한 프로그래밍 도구에 현재 편집 중인 파일에 관한 정보를 제공한다.
   대개 다른 도구가 {lit}`lean`을 호출하므로 사용자가 직접 실행할 일은 드물다.
 * Visual Studio Code나 Emacs 같은 편집기의 플러그인은 {lit}`lean`과 통신해 사용자가 그 정보를 편하게 확인할 수 있도록 보여 준다.

최신 설치 방법은 [Lean 설명서](https://lean-lang.org/lean4/doc/quickstart.html)를 참고하라.

# 예제 표기 방식
%%%
tag := "typographical-conventions"
%%%

Lean에 _입력_하는 코드는 다음과 같이 표시한다.

```anchor add1
def add1 (n : Nat) : Nat := n + 1
```

```anchorTerm add1_7
#eval add1 7
```

위 예제의 마지막 줄에서 {kw}`#eval`로 시작하는 명령은 Lean에 결과를 계산하라고 지시한다.
Lean의 응답은 다음과 같이 표시한다.

```anchorInfo add1_7
8
```

Lean의 오류 메시지는 다음과 같이 표시한다.

```anchorError add1_string
Application type mismatch: The argument
  "seven"
has type
  String
but is expected to have type
  Nat
in the application
  add1 "seven"
```

경고는 다음과 같이 표시한다.

```anchorWarning add1_warn
declaration uses `sorry`
```

# 유니코드
%%%
tag := "unicode"
%%%


Lean에서는 관례적으로 ASCII에 없는 여러 유니코드 문자를 코드에 쓴다.
가령 이 책의 첫 장에 그리스 문자 {lit}`α`, {lit}`β`와 화살표 {lit}`→`가 나온다.
이런 문자를 쓰면 Lean 코드를 일상에서 쓰는 수학 표기와 더 비슷하게 적을 수 있다.

Lean을 기본 설정으로 사용하면 Visual Studio Code와 Emacs 모두에서 역슬래시({lit}`\`) 뒤에 이름을 입력해 이런 문자를 쓸 수 있다.
예를 들어 {lit}`α`를 입력하려면 {lit}`\alpha`를 적는다.
Visual Studio Code에서 어떤 문자의 입력 방법을 알아보려면 해당 문자에 마우스 포인터를 올리고 도움말을 확인한다.
Emacs에서는 해당 문자에 커서를 두고 {lit}`C-c C-k`를 누른다.

# 개정 이력
%%%
tag := "release-history"
number := false
htmlSplit := .never
%%%

## 2025년 10월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--October___-2025"
%%%

최신 안정 버전인 Lean 4.23.0에 맞춰 내용을 갱신하고 함수적 귀납법과 {tactic}`grind` 택틱에 관한 설명을 추가했다.

## 2025년 8월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--August___-2025"
%%%

책에서 코드를 복사해 붙여 넣을 때 생기는 문제를 수정했다.

## 2025년 7월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--July___-2025"
%%%

Lean 4.21에 맞춰 내용을 갱신했다.

## 2025년 6월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--June___-2025"
%%%

Verso로 책의 서식을 다시 구성했다.

## 2025년 4월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--April___-2025"
%%%

내용을 대폭 개정해 Lean 4.18을 기준으로 설명한다.

## 2024년 1월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--January___-2024"
%%%

한 예제 프로그램에서 이전에 잘 작동하던 기능에 생긴 오류를 수정했다.

## 2023년 10월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--October___-2023"
%%%

첫 유지 보수판에서는 여러 작은 문제를 고치고 최신 Lean 버전에 맞춰 본문을 갱신했다.

## 2023년 5월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--May___-2023"
%%%

드디어 책을 완성했다! 4월 사전 공개판에서 여러 세부 사항을 다듬고 사소한 실수를 바로잡았다.

## 2023년 4월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--April___-2023"
%%%

택틱으로 증명을 작성하는 법을 다룬 막간과 마지막 장을 추가했다. 마지막 장에서는 성능과 비용 모델을 살펴보면서 프로그램의 종료와 동등성을 증명한다. 정식 출간 전 마지막 사전 공개판이다.

## 2023년 3월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--March___-2023"
%%%

의존 타입과 인덱스를 갖는 타입족을 이용한 프로그래밍을 다루는 장을 추가했다.

## 2023년 1월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--January___-2023"
%%%

모나드 변환기를 다루는 장을 추가했다. 이 장에서는 {kw}`do` 표기법에서 쓸 수 있는 명령형 기능도 설명한다.

## 2022년 12월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--December___-2022"
%%%

애플리커티브 펑터를 다루는 장을 추가했다. 이 장에서는 구조체와 타입 클래스도 더 자세히 설명한다. 모나드에 관한 설명도 보완했다. 겨울 휴가로 2022년 12월판은 2023년 1월에 공개했다.

## 2022년 11월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--November___-2022"
%%%

모나드로 프로그래밍하는 방법을 다룬 장을 추가했다. 강제 변환에 관한 절에 나오는 JSON 예제도 전체 코드를 볼 수 있도록 보완했다.

## 2022년 10월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--October___-2022"
%%%

타입 클래스에 관한 장을 완성했다. 또 이 장 바로 앞에 명제와 증명, 택틱을 소개하는 짧은 막간을 추가했다. 이런 개념을 조금만 알아도 표준 라이브러리의 몇몇 타입 클래스를 이해하는 데 도움이 된다.

## 2022년 9월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--September___-2022"
%%%

타입 클래스에 관한 장의 전반부를 추가했다. Lean에서 타입 클래스는 연산자를 오버로딩하는 수단이며, 코드를 조직하고 라이브러리의 구조를 잡는 데 중요한 역할을 한다. Lean 스트림 API의 변경 사항도 2장에 반영했다.

## 2022년 8월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--August___-2022"
%%%

세 번째 공개판에는 2장을 추가했다. 프로그램을 컴파일하고 실행하는 방법과 Lean이 부수 효과를 다루는 방식을 설명한다.

## 2022년 7월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--July___-2022"
%%%

두 번째 공개판에서는 1장을 완성했다.

## 2022년 6월
%%%
tag := "Functional-Programming-in-Lean--Introduction--Release-history--June___-2022"
%%%

첫 공개판에는 서론과 1장의 일부를 실었다.

# 저자 소개
%%%
tag := "about-the-author"
%%%

David Thrane Christiansen은 함수형 언어를 20년, 의존 타입을 10년 동안 사용해 왔다.
Daniel P. Friedman과 함께 의존 타입 이론의 핵심 아이디어를 소개하는 책 [_The Little Typer_](https://thelittletyper.com/)를 썼다.
IT University of Copenhagen에서 박사 학위를 받았으며, 재학 중 Idris 언어의 첫 버전 개발에 크게 기여했다.
학계를 떠난 뒤에는 미국 오리건주 포틀랜드의 Galois와 덴마크 코펜하겐의 Deon Digital에서 소프트웨어 개발자로 일했고, Haskell Foundation의 사무총장을 지냈다.
집필 당시에는 [Lean Focused Research Organization](https://lean-fro.org)에서 Lean 개발에 전념하고 있다.

# 라이선스
%%%
tag := "license"
%%%

{creativeCommons}

이 책의 초판은 David Thrane Christiansen이 Microsoft Corporation과 계약을 맺고 집필했다. Microsoft Corporation의 배려로 크리에이티브 커먼즈 저작자표시 4.0 국제 라이선스로 공개할 수 있었다.
저자는 이후 Lean 버전에서 달라진 점을 반영해 초판을 수정했다.
자세한 변경 내역은 [한국어판 소스 코드 저장소](https://github.com/joonion/fp-lean-ko/tree/korean)에서 확인할 수 있다.
