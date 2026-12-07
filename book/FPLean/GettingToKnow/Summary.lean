module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean


set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "요약" =>
%%%
file := "Summary"
tag := "getting-to-know-summary"
%%%

# 식 평가하기
%%%
tag := "Functional-Programming-in-Lean--Getting-to-Know-Lean--Summary--Evaluating-Expressions"
%%%

Lean에서 계산은 식을 평가하는 과정이다.
수학식을 계산할 때처럼 정해진 연산 순서에 따라 부분식을 그 값으로 바꾸어 나가면 결국 식 전체가 하나의 값이 된다.
{kw}`if`나 {kw}`match`를 평가할 때는 먼저 조건이나 패턴 매칭 대상의 값을 구한 다음 해당 분기의 식을 평가한다.

변수에 한 번 값을 주면 그 값은 바뀌지 않는다.
대다수 프로그래밍 언어와 달리 Lean의 변수는 수학에서처럼 값이 들어갈 자리를 나타낸다. 새 값을 써넣을 수 있는 주소가 아니다.
변수가 가리키는 값은 {kw}`def`를 쓴 전역 정의나 {kw}`let`을 쓴 지역 정의에서 정해질 수도 있고, 함수의 이름 있는 인수나 패턴 매칭에서 올 수도 있다.

# 함수
%%%
tag := "Functional-Programming-in-Lean--Getting-to-Know-Lean--Summary--Functions"
%%%

Lean에서 함수는 *일급 값*(first-class value)이다. 다른 함수에 인수로 전달하거나 변수에 저장하는 등 다른 값과 똑같이 쓸 수 있다.
Lean의 모든 함수는 인수를 정확히 하나 받는다.
여러 인수를 받는 함수는 커링으로 표현한다. 첫 번째 인수를 전달하면 나머지 인수를 기다리는 함수가 반환된다.
인수를 받지 않는 함수는 전달할 정보가 없는 {moduleName}`Unit` 타입을 인수로 받아 표현한다.

함수를 만드는 대표적인 방법은 세 가지다.
1. 익명 함수는 {kw}`fun`으로 쓴다.
   예를 들어 {anchorName fragments}`Point`의 두 필드를 맞바꾸는 함수는 {anchorTerm swapLambda}`fun (point : Point) => { x := point.y, y := point.x : Point }`로 쓸 수 있다.
2. 아주 간단한 익명 함수는 소괄호 안에 가운뎃점 {anchorTerm subOneDots}`·`을 하나 이상 넣어 쓴다.
   각 점이 매개변수 하나를 나타내고, 소괄호가 함수 본문의 범위를 정한다.
   예를 들어 인수에서 1을 빼는 함수는 {anchorTerm subOneDots}`fun x => x - 1` 대신 {anchorTerm subOneDots}`(· - 1)`로 쓸 수 있다.
3. {kw}`def`나 {kw}`let`에 매개변수 목록을 적거나 패턴 매칭 표기를 써서 함수를 정의할 수 있다.

# 타입
%%%
tag := "Functional-Programming-in-Lean--Getting-to-Know-Lean--Summary--Types"
%%%

Lean은 모든 식이 타입을 갖는지 검사한다.
{anchorName fragments}`Int`, {anchorName fragments}`Point`, {anchorTerm fragments}`{α : Type} → Nat → α → List α`, {anchorTerm fragments}`Option (String ⊕ (Nat × String))` 같은 타입은 식을 평가해서 어떤 값을 얻을 수 있는지 알려 준다.
다른 언어에서처럼 Lean에서도 타입으로 프로그램의 간단한 명세를 표현할 수 있다. Lean 컴파일러가 이를 검사하므로 어떤 종류의 단위 테스트는 따로 작성할 필요가 없다.
Lean의 타입은 대다수 언어와 달리 임의의 수학적 내용까지 표현할 수 있어 프로그래밍과 정리 증명을 하나로 잇는다.
이 책에서는 정리 증명을 깊이 다루지 않는다. 더 알고 싶다면 _[Theorem Proving in Lean 4](https://leanprover.github.io/theorem_proving_in_lean4/)_를 참고하라.

어떤 식에는 둘 이상의 타입을 부여할 수 있다.
예를 들어 {lit}`3`은 {anchorName fragments}`Int`일 수도 있고 {anchorName fragments}`Nat`일 수도 있다.
Lean에서는 같은 대상에 타입이 둘 있다고 보기보다는, 타입이 {anchorName fragments}`Nat`인 식과 타입이 {anchorName fragments}`Int`인 식을 우연히 똑같은 표기로 쓴다고 이해하는 편이 좋다.

Lean이 타입을 자동으로 알아낼 때도 있지만 사용자가 직접 알려 주어야 할 때도 많다. 그만큼 Lean의 타입 체계가 표현할 수 있는 범위가 넓기 때문이다.
Lean이 찾아낸 타입이 의도와 다를 수도 있다. 예를 들어 {lit}`3`을 {anchorName fragments}`Int`로 쓰고 싶어도 다른 제약이 없으면 Lean은 {anchorName fragments}`Nat`으로 추론한다.
대체로 타입은 명시하고 아주 명백한 경우만 Lean에 맡기는 것이 좋다.
그러면 오류 메시지도 더 유용해지고 코드를 작성한 의도도 잘 드러난다.

타입을 인수로 받는 함수나 데이터 타입을 _다형적_이라고 한다.
다형성을 이용하면 리스트의 원소 타입에 관계없이 길이를 계산하는 프로그램 등을 작성할 수 있다.
Lean에서는 타입도 일급 값이므로 다형성을 위한 별도 구문 없이 타입을 다른 인수처럼 전달한다.
함수 타입에서 인수에 이름을 붙이면 뒤에 오는 타입이 그 이름을 참조할 수 있다. 함수를 인수에 적용한 결과 항의 타입은 그 이름에 실제 인수 값을 대입해 구한다.

# 구조체와 귀납적 타입
%%%
tag := "Functional-Programming-in-Lean--Getting-to-Know-Lean--Summary--Structures-and-Inductive-Types"
%%%

{kw}`structure`나 {kw}`inductive`를 써서 완전히 새로운 데이터 타입을 도입할 수 있다.
정의의 나머지 부분이 똑같더라도 새 타입을 다른 타입과 동등하게 취급하지 않는다.
데이터 타입의 _생성자_는 그 타입의 값을 만드는 방법을 나타내며, 각 생성자는 정해진 수의 인수를 받는다.
객체 지향 언어의 생성자가 할당된 객체를 초기화하는 코드를 실행하는 것과 달리, Lean의 생성자는 데이터를 그대로 담는다.

보통 {kw}`structure`로 곱 타입을 도입하고 {kw}`inductive`로 합 타입을 도입한다. 곱 타입에는 인수를 몇 개든 받을 수 있는 생성자 하나가 있고, 합 타입에는 서로 다른 생성자가 여럿 있다.
{kw}`structure`로 정의한 데이터 타입에는 필드마다 접근 함수가 하나씩 생긴다.
구조체와 귀납적 데이터 타입 모두 패턴 매칭으로 처리할 수 있다. 생성자 호출 구문의 일부를 패턴으로 써서 생성자 안에 저장된 값을 꺼낸다.
따라서 값을 만드는 방법을 알면 패턴 매칭으로 그 값을 사용하는 방법도 알 수 있다.

# 문자열과 슬라이스
%%%
tag := "Functional-Programming-in-Lean--Getting-to-Know-Lean--Summary--Strings-and-Slices"
%%%

문자열은 문자의 열이며, 각 문자는 유니코드 코드 포인트 하나다.
실행 시에는 UTF-8로 인코딩한 바이트 배열과 미리 세어 둔 문자 개수 필드로 표현한다.
Lean은 순수 함수형 언어이므로 문자열 양 끝의 공백을 없애는 연산 등은 보통 문자열을 복사해야 한다.
많은 문자열 함수는 이를 피하려고 문자열에 대한 참조와 시작·끝 위치를 함께 담은 {tech (key := "string slice")}[문자열 슬라이스]를 반환한다.
슬라이스는 시작·끝 위치를 조정해서 다룰 수 있어 문자열을 복사하지 않아도 된다.

# 재귀
%%%
tag := "Functional-Programming-in-Lean--Getting-to-Know-Lean--Summary--Recursion"
%%%

정의를 작성하면서 정의 중인 이름을 참조하면 재귀적 정의가 된다.
Lean은 프로그래밍 언어이면서 대화형 정리 증명기이므로 재귀적 정의에 몇 가지 제약을 둔다.
논리 체계에서 순환 정의를 허용하면 모순이 생길 수 있기 때문이다.

재귀적 정의가 Lean의 논리를 해치지 않으려면 어떤 인수로 호출하든 모든 재귀 함수가 종료한다는 것을 Lean이 증명할 수 있어야 한다.
실제로는 모든 재귀 호출이 입력보다 구조적으로 작은 부분을 받아 매번 기저 사례에 가까워지거나, 함수가 항상 종료한다는 다른 근거를 사용자가 제시해야 한다.
마찬가지로 재귀적 귀납 타입의 생성자에는 _그 타입을 입력으로 받는_ 함수를 인수로 둘 수 없다. 허용하면 종료하지 않는 함수를 표현할 수 있기 때문이다.
