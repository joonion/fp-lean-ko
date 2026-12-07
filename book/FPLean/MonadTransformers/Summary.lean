module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.MonadTransformers"

#doc (Manual) "요약" =>
%%%
file := "Summary"
tag := "monad-transformer-summary"
%%%

# 모나드 조합하기
%%%
tag := "Functional-Programming-in-Lean--Monad-Transformers--Summary--Combining-Monads"
%%%

모나드를 처음부터 작성할 때 각 효과를 더하는 방법에는 일정한 패턴이 있다. 리더 효과를 더하려면 모나드의 타입을 환경을 인수로 받는 함수로 만든다. 상태 효과는 초기 상태를 받아 결과값과 최종 상태의 쌍을 반환하는 함수로 표현한다. 실패나 예외는 반환 타입에 합 타입을 넣어 더하고, 로그 기록이나 그 밖의 출력은 곱 타입을 넣어 더한다. 기존 모나드를 반환 타입의 일부로 삼으면 그 효과까지 새 모나드에서 쓸 수 있다.

기저 모나드에 효과를 하나 더하는 _모나드 변환기_를 정의하면 이런 설계 패턴을 재사용 가능한 라이브러리 구성 요소로 만들 수 있다. 모나드 변환기는 더 단순한 모나드 타입을 인수로 받아 효과를 더한 모나드 타입을 반환한다. 모나드 변환기는 적어도 다음 인스턴스를 제공해야 한다.
 1. 안쪽 타입이 이미 모나드라고 가정하는 {anchorName Summary}`Monad` 인스턴스
 2. 안쪽 모나드의 작업을 변환된 모나드의 작업으로 바꾸는 {anchorName Summary}`MonadLift` 인스턴스

모나드 변환기는 다형 구조체나 귀납적 데이터 타입으로 구현할 수도 있지만, 대개는 기저 모나드의 타입을 받아 효과를 더한 모나드의 타입을 반환하는 함수로 구현한다.

# 효과를 위한 타입 클래스
%%%
tag := "Functional-Programming-in-Lean--Monad-Transformers--Summary--Type-Classes-for-Effects"
%%%

특정 효과를 구현할 때 흔히 쓰는 설계 패턴은 세 가지를 함께 정의하는 것이다. 그 효과가 있는 모나드, 다른 모나드에 그 효과를 더하는 모나드 변환기, 그 효과에 대한 공통 인터페이스를 제공하는 타입 클래스다. 그러면 프로그램은 필요한 효과만 명시하고, 호출하는 쪽에서는 그 효과를 갖춘 모나드 중 어느 것이든 제공할 수 있다.

부가적인 타입 정보를 출력 매개변수로 삼기도 하고 그렇지 않기도 한다. 상태를 제공하는 모나드의 상태 타입이나 예외를 제공하는 모나드의 예외 타입이 그런 정보다. 각 종류의 효과를 한 번씩만 쓰는 간단한 프로그램에서는 출력 매개변수가 특히 유용하다. 반면 같은 효과의 인스턴스를 여러 번 쓰면 타입 검사기가 잘못된 타입을 너무 일찍 선택할 위험이 있다. 따라서 보통 두 버전을 모두 제공하고, 일반 매개변수를 쓰는 타입 클래스의 이름 끝에는 {lit}`-Of`를 붙인다.

# 모나드 변환기는 항상 서로 교환 가능하지는 않다
%%%
tag := "Functional-Programming-in-Lean--Monad-Transformers--Summary--Monad-Transformers-Don___t-Commute"
%%%

모나드를 구성하는 변환기의 순서를 바꾸면 그 모나드를 사용하는 프로그램의 의미가 달라질 수 있다. 예를 들어 {anchorName Summary}`StateT`와 {anchorTerm Summary}`ExceptT`의 순서에 따라 예외가 발생하면 그동안의 상태 변경이 사라지는 프로그램도, 그대로 남는 프로그램도 얻을 수 있다. 대부분의 명령형 언어는 후자만 제공한다. 모나드 변환기로는 둘 다 표현할 수 있는 만큼 주어진 문제에 어느 쪽이 맞는지 주의 깊게 선택해야 한다.

# 모나드 변환기를 위한 {kw}`do` 표기법
%%%
tag := "Functional-Programming-in-Lean--Monad-Transformers--Summary--do--Notation-for-Monad-Transformers"
%%%

Lean의 {kw}`do` 블록에서는 값과 함께 블록을 즉시 끝내는 조기 반환, 가변 지역 변수, {kw}`break`와 {kw}`continue`를 쓸 수 있는 {kw}`for` 반복문, 분기가 하나뿐인 {kw}`if` 문을 지원한다. 명령형 기능을 도입하면 Lean에서 증명을 작성하는 데 방해가 될 듯 보이지만, 실제로는 모나드 변환기를 흔히 쓰는 방식에 더 편리한 표기를 제공할 뿐이다. 내부적으로는 {kw}`do` 블록의 모나드가 무엇이든 {anchorName Summary}`ExceptT`와 {anchorName Summary}`StateT`를 적절히 적용해 이런 효과를 더한다.
