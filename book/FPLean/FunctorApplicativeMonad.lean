module
public import VersoManual
import FPLean.Examples
import FPLean.FunctorApplicativeMonad.Inheritance
import FPLean.FunctorApplicativeMonad.Applicative
import FPLean.FunctorApplicativeMonad.ApplicativeContract
import FPLean.FunctorApplicativeMonad.Alternative
import FPLean.FunctorApplicativeMonad.Universes
import FPLean.FunctorApplicativeMonad.Complete
import FPLean.FunctorApplicativeMonad.Summary


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad"

#doc (Manual) "펑터, 애플리커티브 펑터, 모나드" =>
%%%
file := "Functors___-Applicative-Functors___-and-Monads"
tag := "Functional-Programming-in-Lean--Functors___-Applicative-Functors___-and-Monads"
%%%

{anchorTerm FunctorPair}`Functor`와 {moduleName}`Monad`는 모두 타입 인수를 하나 더 받아야 하는 타입에 어떤 연산을 쓸 수 있는지 설명한다. 이렇게 이해해 볼 수 있다. {anchorTerm FunctorPair}`Functor`는 안에 담긴 데이터를 변환할 수 있는 컨테이너를 나타내고, {moduleName}`Monad`는 부수 효과가 있는 프로그램을 표현한다. 하지만 이 설명만으로는 충분하지 않다. {moduleName}`Option`에는 {moduleName}`Functor` 인스턴스와 {moduleName}`Monad` 인스턴스가 모두 있다. 값이 있을 수도 없을 수도 있다는 뜻인 _동시에_, 값을 반환하지 못할 수도 있는 계산을 나타낸다.

자료구조로 보면 {anchorName AlternativeOption}`Option`은 널 허용 타입이나 원소가 최대 하나인 리스트와 비슷하다. 제어 구조로 보면 {anchorName AlternativeOption}`Option`은 결과를 내지 않고 일찍 끝날 수도 있는 계산이다. 보통 {anchorName FunctorValidate}`Functor` 인스턴스를 쓰는 프로그램은 {anchorName AlternativeOption}`Option`을 자료구조로 쓴다고 생각하면 이해하기 쉽다. {anchorName MonadExtends}`Monad` 인스턴스를 쓰는 프로그램은 계산 도중 실패하면 그 자리에서 끝낼 수 있도록 {anchorName AlternativeOption}`Option`을 쓴다고 보면 이해하기 쉽다. 함수형 프로그래밍에 익숙해지려면 두 관점을 자유롭게 오갈 수 있어야 한다.

펑터와 모나드 사이에는 더 깊은 관계가 있다. _모든 모나드는 펑터다._ 그 역은 성립하지 않으므로 모나드라는 추상화가 펑터보다 더 강력하다고도 말할 수 있다. 둘 사이에는 _애플리커티브 펑터_(applicative functor)라는 추상화가 하나 더 있다. 여러 흥미로운 프로그램을 작성할 만큼 강력하면서도 {anchorName MonadExtends}`Monad` 인터페이스를 쓸 수 없는 라이브러리까지 구현할 수 있다. {anchorName ApplicativeValidate}`Applicative` 타입 클래스는 애플리커티브 펑터에서 오버로딩할 수 있는 연산을 제공한다. 모든 모나드는 애플리커티브 펑터이고 모든 애플리커티브 펑터는 펑터이지만, 어느 쪽도 역은 성립하지 않는다.

{include 1 FPLean.FunctorApplicativeMonad.Inheritance}

{include 1 FPLean.FunctorApplicativeMonad.Applicative}

{include 1 FPLean.FunctorApplicativeMonad.ApplicativeContract}

{include 1 FPLean.FunctorApplicativeMonad.Alternative}

{include 1 FPLean.FunctorApplicativeMonad.Universes}

{include 1 FPLean.FunctorApplicativeMonad.Complete}

{include 1 FPLean.FunctorApplicativeMonad.Summary}
