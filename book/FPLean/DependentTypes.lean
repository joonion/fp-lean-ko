module
public import VersoManual
import FPLean.Examples

import FPLean.DependentTypes.IndexedFamilies
import FPLean.DependentTypes.UniversePattern
import FPLean.DependentTypes.TypedQueries
import FPLean.DependentTypes.IndicesParametersUniverses
import FPLean.DependentTypes.Pitfalls
import FPLean.DependentTypes.Summary

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.DependentTypes"

#doc (Manual) "의존 타입으로 프로그래밍하기" =>
%%%
file := "Programming-with-Dependent-Types"
tag := "dependent-types"
%%%

대부분의 정적 타입 언어에서는 타입과 프로그램이 엄격하게 구분된다. 문법도 다르고 쓰이는 시점도 다르다. 타입은 보통 컴파일할 때 프로그램이 정해진 불변 조건을 지키는지 검사하는 데 쓰인다. 프로그램이 실제로 계산을 수행하는 때는 실행 시점이다. 두 영역이 만나는 사례로는 실행 시점에 어떤 타입의 인스턴스인지 확인하는 연산이나 타입을 변환하는 캐스트가 있다. 이런 연산은 타입 검사기가 달리 얻을 수 없는 정보를 제공하며, 그 정보는 실행 시점에 확인한다. 결국 프로그램 안에 타입을 넣고 그 타입에 제한적인 실행 의미를 부여하는 방식으로 두 영역이 만난다.

Lean에서는 경계가 이처럼 엄격하지 않다. 프로그램이 타입을 계산할 수도 있고 타입 안에 프로그램이 들어갈 수도 있다. 타입 안에 프로그램을 넣으면 컴파일 시점에도 프로그램의 계산 능력을 온전히 활용할 수 있다. 또 함수에서 타입을 반환할 수 있으므로 프로그래밍할 때 타입 자체도 다른 값과 마찬가지로 다룰 수 있다.

*의존 타입*(dependent type)은 그 안에 타입 이외의 식이 들어 있는 타입이다. 흔히 함수 인수에 이름을 붙이고 그 이름을 반환 타입에서 참조할 때 의존 타입이 나타난다. 예를 들어 함수 {anchorName natOrStringThree}`natOrStringThree`는 인수로 받은 {anchorName natOrStringThree}`Bool` 값에 따라 자연수나 문자열을 반환한다.

```anchor natOrStringThree
def natOrStringThree (b : Bool) : if b then Nat else String :=
  match b with
  | true => (3 : Nat)
  | false => "three"
```

앞에서 만난 의존 타입의 예를 더 살펴보자.
 * {ref "polymorphism"}[다형성을 소개한 절]에서 본 {anchorName posOrNegThree (module:= Examples.Intro)}`posOrNegThree`는 인수의 값에 따라 반환 타입이 달라진다.
 * {ref "literal-numbers"}[{anchorName OfNat (module := Examples.Classes)}`OfNat` 타입 클래스]는 실제로 사용한 자연수 리터럴에 의존한다.
 * 검증기 예제의 {ref "validated-input"}[{anchorName CheckedInput (module := Examples.FunctorApplicativeMonad)}`CheckedInput` 구조체]는 검증이 이루어진 연도에 의존한다.
 * {ref "subtypes"}[서브타입]에는 특정한 값을 참조하는 명제가 들어 있다.
 * {ref "props-proofs-indexing"}[배열의 인덱스 표기]의 유효성을 결정하는 명제를 비롯해 의미 있는 명제는 사실상 모두 값을 포함하는 타입이므로 의존 타입이다.

의존 타입을 쓰면 타입 시스템의 표현력이 크게 높아진다. 인수 값에 따라 반환 타입을 달리할 수 있어 다른 타입 시스템에서는 타입을 부여하기 어려운 프로그램도 작성할 수 있다. 동시에 타입 시그니처에서 함수가 반환할 수 있는 값에 제약을 걸 수 있으므로 강한 불변 조건도 컴파일 시점에 보장할 수 있다.

다만 의존 타입 프로그래밍은 상당히 복잡할 수 있고 함수형 프로그래밍과 별도로 익혀야 할 기법도 많다. 풍부한 명세를 표현할 수 있는 만큼 그 명세를 충족하는 일도 까다로워, 풀기 어려운 조건을 스스로 만들어 놓고 프로그램을 완성하지 못할 수도 있다. 반대로 그 과정에서 문제를 새롭게 이해하면 실제로 구현할 수 있는 타입으로 명세를 다듬을 수 있다. 이 장은 의존 타입 프로그래밍의 첫걸음만 다룬다. 이 주제만으로도 책 한 권을 쓸 만큼 내용이 깊다.

{include 1 FPLean.DependentTypes.IndexedFamilies}

{include 1 FPLean.DependentTypes.UniversePattern}

{include 1 FPLean.DependentTypes.TypedQueries}

{include 1 FPLean.DependentTypes.IndicesParametersUniverses}

{include 1 FPLean.DependentTypes.Pitfalls}

{include 1 FPLean.DependentTypes.Summary}
