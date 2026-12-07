module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads.Class"

#doc (Manual) "요약" =>
%%%
file := "Summary"
tag := "monads-summary"
%%%

# 부수 효과 표현하기
%%%
tag := "Functional-Programming-in-Lean--Monads--Summary--Encoding-Side-Effects"
%%%

Lean은 순수 함수형 언어다. 즉 가변 변수, 로그 기록, 예외 같은 부수 효과가 언어에 내장되어 있지 않다. 하지만 함수와 귀납적 타입 또는 구조체를 조합하면 대부분의 부수 효과를 _표현_할 수 있다. 예를 들어 변경 가능한 상태는 초기 상태를 받아 최종 상태와 결과를 쌍으로 반환하는 함수로 표현한다. 예외는 성공적인 종료와 오류를 나타내는 생성자가 있는 귀납적 타입으로 표현할 수 있다.

이렇게 표현한 효과의 묶음은 각각 하나의 타입이다. 따라서 프로그램이 어떤 효과를 쓰는지는 그 타입에 드러난다. 함수형 프로그래밍에서도 효과를 쓸 수 있다. 다만 어떤 효과를 쓰는지 _정직하게_ 밝혀야 한다. Lean의 타입 시그니처에는 함수가 기대하는 인수의 타입과 반환하는 결과의 타입뿐 아니라 사용할 수 있는 효과까지 나타난다.

# 모나드 타입 클래스
%%%
tag := "Functional-Programming-in-Lean--Monads--Summary--The-Monad-Type-Class"
%%%

어디서나 효과를 쓸 수 있는 언어에서도 순수 함수형 프로그램을 작성할 수 있다. 예를 들어 {python}`2 + 3`은 아무 효과도 없는 올바른 Python 프로그램이다. 한편 효과가 있는 프로그램을 조합하려면 효과가 일어날 순서를 정할 방법이 있어야 한다. 변수를 바꾸기 전에 예외를 던지는지, 바꾼 뒤에 던지는지에 따라 결과가 다르기 때문이다.

{anchorName FakeMonad}`Monad` 타입 클래스는 이 두 가지 중요한 성질을 담는다. 메서드는 두 가지다. {anchorName FakeMonad}`pure`는 효과가 없는 프로그램을 나타내고, {anchorName FakeMonad}`bind`는 효과가 있는 프로그램을 차례로 연결한다. {anchorName FakeMonad}`Monad` 인스턴스가 지켜야 할 법칙 덕분에 {anchorName FakeMonad}`pure`와 {anchorName FakeMonad}`bind`가 실제로 순수 계산과 계산 순서를 각각 표현한다.

# 모나드의 {kw}`do` 표기법
%%%
tag := "Functional-Programming-in-Lean--Monads--Summary--do--Notation-for-Monads"
%%%

{kw}`do` 표기법은 {moduleName}`IO`뿐 아니라 어느 모나드에나 쓸 수 있다. 덕분에 모나드를 쓰는 프로그램도 문장 중심 언어에서처럼 문장을 차례로 이어 쓰는 방식으로 작성할 수 있다. 또한 {kw}`do` 표기법에서는 중첩 작업처럼 코드를 간결하게 만드는 여러 표기를 쓸 수 있다. 내부적으로 {kw}`do`로 작성한 프로그램은 {lit}`>>=`를 적용하는 코드로 바뀐다.

# 사용자 정의 모나드
%%%
tag := "Functional-Programming-in-Lean--Monads--Summary--Custom-Monads"
%%%

언어마다 제공하는 부수 효과가 다르다. 대부분의 언어에서는 가변 변수와 파일 입출력을 쓸 수 있지만 모든 언어가 예외 같은 기능을 제공하지는 않는다. Icon의 탐색 기반 프로그램 실행, Scheme과 Ruby의 연속, Common Lisp의 재개 가능한 예외처럼 드물거나 어느 한 언어에서만 볼 수 있는 효과도 있다. 모나드로 효과를 표현하면 언어가 제공하는 효과에 얽매이지 않는다는 장점이 있다. Lean은 어떤 모나드로든 편리하게 프로그래밍하도록 설계했으므로 응용 프로그램에 꼭 맞는 부수 효과만 골라 쓸 수 있다.

# {lit}`IO` 모나드
%%%
tag := "Functional-Programming-in-Lean--Monads--Summary--The--IO--Monad"
%%%

Lean에서는 현실 세계에 영향을 줄 수 있는 프로그램을 {moduleName}`IO` 작업으로 작성한다. {moduleName}`IO`는 여러 모나드 중 하나다. {moduleName}`IO` 모나드는 상태와 예외를 표현한다. 상태로 세계의 상태를 추적하고 예외로 실패와 복구를 나타낸다.
