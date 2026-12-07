module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad.ActualDefs"

#doc (Manual) "요약" =>
%%%
file := "Summary"
tag := "structure-applicative-monad-summary"
%%%

# 타입 클래스와 구조체
%%%
tag := "Functional-Programming-in-Lean--Functors___-Applicative-Functors___-and-Monads--Summary--Type-Classes-and-Structures"
%%%

내부적으로 타입 클래스는 구조체로 표현한다. 클래스를 정의하면 구조체가 생기고 빈 인스턴스 표도 만들어진다. 인스턴스를 정의하면 해당 구조체 타입의 값이나 구조체 값을 반환할 수 있는 함수가 생기며 표에 항목이 추가된다. 인스턴스 탐색은 이 표들을 참고해 인스턴스를 구성하는 과정이다. 구조체와 클래스 모두 필드에 기본값을 제공할 수 있다. 클래스에서는 이 기본값이 메서드의 기본 구현이다.

# 구조체와 상속
%%%
tag := "Functional-Programming-in-Lean--Functors___-Applicative-Functors___-and-Monads--Summary--Structures-and-Inheritance"
%%%

구조체는 다른 구조체를 상속할 수 있다. 내부적으로 다른 구조체를 상속하는 구조체는 원래 구조체의 값을 필드로 담는다. 이처럼 한 구조체 안에 다른 구조체를 넣어 상속을 구현한다. 다중 상속에서는 다이아몬드 문제를 피하고자 나중에 지정한 부모 구조체에서 겹치지 않는 필드만 가져온다. 보통이라면 부모 구조체 값을 꺼낼 함수가 이 경우에는 필드로 부모 값을 구성한다. 레코드의 점 표기법도 구조체의 상속 관계를 고려한다.

타입 클래스는 구조체에 자동화 기능을 더한 것이므로 이 기능들은 타입 클래스에서도 모두 쓸 수 있다. 기본 메서드까지 활용하면 인터페이스를 세분해 계층을 만들면서도 사용자에게 큰 부담을 지우지 않을 수 있다. 큰 클래스가 상속하는 작은 클래스의 구현은 자동으로 얻을 수 있기 때문이다.

# 애플리커티브 펑터
%%%
tag := "Functional-Programming-in-Lean--Functors___-Applicative-Functors___-and-Monads--Summary--Applicative-Functors"
%%%

애플리커티브 펑터는 다음 두 연산을 더 갖춘 펑터다.
 * {anchorName Applicative}`pure`는 {anchorName Monad}`Monad`에 쓰는 연산과 같다.
 * {anchorName Seq}`seq`는 펑터의 문맥 안에서 함수를 적용할 수 있게 한다.

모나드로는 제어 흐름을 갖춘 임의의 프로그램을 표현할 수 있지만, 애플리커티브 펑터로는 함수 인수를 왼쪽에서 오른쪽으로 실행하는 구조만 표현할 수 있다. 표현력이 제한된 만큼 인터페이스를 쓰는 프로그램이 제어할 수 있는 부분은 줄고 메서드를 구현하는 쪽의 자유는 커진다. 실제로 유용한 타입 중에는 {anchorName Applicative}`Applicative`를 구현할 수 있어도 {anchorName Monad}`Monad`는 구현할 수 없는 것이 있다.

{anchorName HonestFunctor}`Functor`, {anchorName Applicative}`Applicative`, {anchorName Monad}`Monad` 타입 클래스는 표현력에 따라 계층을 이룬다. {anchorName HonestFunctor}`Functor`에서 {anchorName Monad}`Monad` 쪽으로 갈수록 더 강력한 프로그램을 작성할 수 있지만, 그만큼 해당 클래스를 구현할 수 있는 타입은 줄어든다. 다형 프로그램에서는 필요한 일을 할 수 있는 가장 약한 추상화를 쓰고, 데이터 타입에는 제공할 수 있는 가장 강한 인스턴스를 정의하는 편이 좋다. 그래야 코드를 폭넓게 재사용할 수 있다. 더 강한 타입 클래스가 더 약한 클래스를 상속하므로 {anchorName Monad}`Monad`를 구현하면 {anchorName HonestFunctor}`Functor`와 {anchorName Applicative}`Applicative`의 구현도 자동으로 얻는다.

클래스마다 구현할 메서드가 있고, 각 메서드가 추가로 지켜야 할 규칙을 정한 법칙이 있다. 이 인터페이스에 맞춰 작성한 프로그램은 그 규칙이 지켜진다고 가정하므로 규칙을 어기면 오작동할 수 있다. {anchorName Applicative}`Applicative`의 메서드로 정의한 {anchorName HonestFunctor}`Functor` 메서드의 기본 구현과 {anchorName Monad}`Monad`의 메서드로 정의한 {anchorName Applicative}`Applicative` 메서드의 기본 구현은 이 규칙을 지킨다.

# 유니버스
%%%
tag := "Functional-Programming-in-Lean--Functors___-Applicative-Functors___-and-Monads--Summary--Universes"
%%%

Lean을 프로그래밍 언어와 정리 증명기 양쪽으로 쓰려면 언어에 몇 가지 제약이 필요하다. 예를 들어 재귀 함수는 반드시 종료하거나, {kw}`partial`로 표시하고 값이 존재하는 타입을 반환하도록 작성해야 한다. 또한 특정한 논리적 역설을 타입으로 표현할 수 없어야 한다.

일부 역설을 막는 제약으로, 모든 타입은 어느 한 _유니버스_에 속한다. {anchorTerm extras}`Prop`, {anchorTerm extras}`Type`, {anchorTerm extras}`Type 1`, {anchorTerm extras}`Type 2` 등이 유니버스다. 이 타입들은 다른 타입을 분류한다. {anchorTerm extras}`0`과 {anchorTerm extras}`17`의 타입이 {anchorName extras}`Nat`이듯이 {anchorName extras}`Nat` 자체의 타입은 {anchorTerm extras}`Type`이고 {anchorTerm extras}`Type`의 타입은 {anchorTerm extras}`Type 1`이다. 타입을 인수로 받는 함수의 타입은 그 인수가 속하는 유니버스보다 더 큰 유니버스에 속해야 한다.

선언하는 데이터 타입마다 유니버스가 정해져 있으므로 타입 자체를 데이터처럼 다루는 코드를 작성하다 보면 금세 번거로워진다. {anchorTerm extras}`Type 1`에서 인수를 받으려면 다형 타입을 일일이 복사해 고쳐야 하기 때문이다. 일반적인 다형성 덕분에 프로그램이 타입을 인수로 받을 수 있듯이, _유니버스 다형성_ 덕분에 Lean 프로그램과 데이터 타입이 유니버스 수준을 인수로 받을 수 있다. 보통 Lean에서 다형 연산을 제공하는 라이브러리를 구현할 때는 유니버스 다형성을 쓰는 편이 좋다.
