module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.DependentTypes.IndicesParameters"

#doc (Manual) "인덱스, 매개변수, 유니버스 수준" =>
%%%
file := "Indices___-Parameters___-and-Universe-Levels"
tag := "indices-parameters-universe-levels"
%%%

귀납적 타입의 인덱스와 매개변수를 구별하는 이유는 단지 생성자마다 어느 인수가 달라지고 어느 인수가 그대로인지를 설명하기 위해서만은 아니다. 귀납적 타입과 그 인수의 유니버스 수준 사이의 관계를 정할 때도 그 인수가 매개변수인지 인덱스인지가 중요하다. 특히 귀납적 타입은 매개변수와 같은 수준의 유니버스에 속할 수 있지만, 인덱스보다는 더 큰 유니버스에 속해야 한다. Lean을 프로그래밍 언어이자 정리 증명기로 쓰려면 이 제약이 필요하다. 그렇지 않으면 Lean의 논리 체계에 모순이 생긴다. 직접 선언을 바꾸고 오류 메시지를 읽어 보면 이러한 규칙과, 타입의 인수가 매개변수인지 인덱스인지를 가르는 정확한 기준을 알아볼 수 있다.

보통 귀납적 타입을 정의할 때는 매개변수를 콜론 앞에, 인덱스를 콜론 뒤에 둔다. 매개변수에는 함수 인수처럼 이름을 붙이고 인덱스는 타입만 적는다. {anchorName Vect (module := Examples.DependentTypes)}`Vect`의 정의를 보자.

```anchor Vect (module := Examples.DependentTypes)
inductive Vect (α : Type u) : Nat → Type u where
   | nil : Vect α 0
   | cons : α → Vect α n → Vect α (n + 1)
```
이 정의에서 {anchorName Vect (module:=Examples.DependentTypes)}`α`는 매개변수이고 {anchorName Vect (module:=Examples.DependentTypes)}`Nat`은 인덱스다. 매개변수는 정의 전체에서 참조할 수 있다. 예를 들어 {anchorName consNotLengthN (module:=Examples.DependentTypes)}`Vect.cons`는 첫 번째 인수의 타입으로 {anchorName Vect (module:=Examples.DependentTypes)}`α`를 쓴다. 다만 매개변수는 언제나 일관되게 써야 한다. 인덱스는 생성자에 따라 달라질 수 있으므로 데이터 타입 선언의 맨 앞에서 인수로 받지 않고 각 생성자에서 개별적으로 값을 정한다.


매개변수가 있는 아주 간단한 데이터 타입으로 {anchorName WithParameter}`WithParameter`가 있다.

```anchor WithParameter
inductive WithParameter (α : Type u) : Type u where
  | test : α → WithParameter α
```
매개변수와 귀납적 타입 자체에 모두 유니버스 수준 {anchorTerm WithParameter}`u`를 쓸 수 있다. 이처럼 매개변수를 둔다고 해서 데이터 타입의 유니버스 수준을 한 단계 올려야 하는 것은 아니다. 마찬가지로 매개변수가 여럿이면 그중 가장 큰 수준을 귀납적 타입에 쓰면 된다.

```anchor WithTwoParameters
inductive WithTwoParameters (α : Type u) (β : Type v) : Type (max u v) where
  | test : α → β → WithTwoParameters α β
```
매개변수는 데이터 타입의 유니버스 수준을 올리지 않으므로 인덱스보다 다루기 편할 때가 있다. Lean은 콜론 뒤에 인덱스처럼 적었어도 실제로는 매개변수처럼 쓰는 인수가 있는지 찾아서 매개변수로 취급한다. 다음 두 귀납적 데이터 타입 모두 매개변수가 콜론 뒤에 있다.

```anchor WithParameterAfterColon
inductive WithParameterAfterColon : Type u → Type u where
  | test : α → WithParameterAfterColon α
```

```anchor WithParameterAfterColon2
inductive WithParameterAfterColon2 : Type u → Type u where
  | test1 : α → WithParameterAfterColon2 α
  | test2 : WithParameterAfterColon2 α
```

데이터 타입의 첫 선언에서 매개변수에 이름을 붙이지 않으면 생성자마다 다른 이름을 써도 된다. 각 생성자 안에서 일관되게 쓰기만 하면 된다. Lean은 다음 선언을 받아들인다.

```anchor WithParameterAfterColonDifferentNames
inductive WithParameterAfterColonDifferentNames : Type u → Type u where
  | test1 : α → WithParameterAfterColonDifferentNames α
  | test2 : β → WithParameterAfterColonDifferentNames β
```
하지만 매개변수 이름을 명시해서 데이터 타입을 선언했다면 이렇게 바꿔 쓸 수 없다.
```anchor WithParameterBeforeColonDifferentNames
inductive WithParameterBeforeColonDifferentNames (α : Type u) : Type u where
  | test1 : α → WithParameterBeforeColonDifferentNames α
  | test2 : β → WithParameterBeforeColonDifferentNames β
```
```anchorError WithParameterBeforeColonDifferentNames
Mismatched inductive type parameter in
  WithParameterBeforeColonDifferentNames β
The provided argument
  β
is not definitionally equal to the expected parameter
  α

Note: The value of parameter `α` must be fixed throughout the inductive declaration. Consider making this parameter an index if it must vary.
```
마찬가지로 인덱스에 이런 방식으로 이름을 붙이려고 하면 오류가 난다.
```anchor WithNamedIndex
inductive WithNamedIndex (α : Type u) : Type (u + 1) where
  | test1 : WithNamedIndex α
  | test2 : WithNamedIndex α → WithNamedIndex α → WithNamedIndex (α × α)
```
```anchorError WithNamedIndex
Mismatched inductive type parameter in
  WithNamedIndex (α × α)
The provided argument
  α × α
is not definitionally equal to the expected parameter
  α

Note: The value of parameter `α` must be fixed throughout the inductive declaration. Consider making this parameter an index if it must vary.
```

알맞은 유니버스 수준을 쓰고 인덱스를 콜론 뒤에 두면 Lean이 받아들이는 선언이 된다.

```anchor WithIndex
inductive WithIndex : Type u → Type (u + 1) where
  | test1 : WithIndex α
  | test2 : WithIndex α → WithIndex α → WithIndex (α × α)
```


귀납적 타입 선언에서 콜론 뒤에 놓인 인수라도 모든 생성자에서 일관되게 쓰면 Lean은 이를 매개변수로 판단할 수 있다. 그렇더라도 모든 매개변수는 모든 인덱스보다 앞에 있어야 한다. 인덱스 뒤에 매개변수를 두려고 하면 Lean은 그 인수도 인덱스로 취급하므로 데이터 타입의 유니버스 수준을 높여야 한다.
```anchor ParamAfterIndex
inductive ParamAfterIndex : Nat → Type u → Type u where
  | test1 : ParamAfterIndex 0 γ
  | test2 : ParamAfterIndex n γ → ParamAfterIndex k γ → ParamAfterIndex (n + k) γ
```
```anchorError ParamAfterIndex
Invalid universe level in constructor `ParamAfterIndex.test1`: Parameter `γ` has type
  Type u
at universe level
  u + 2
which is not less than or equal to the inductive type's resulting universe level
  u + 1
```

매개변수가 꼭 타입이어야 하는 것은 아니다. 다음 예처럼 {anchorName NatParamFour}`Nat` 같은 보통 데이터 타입의 값도 매개변수로 쓸 수 있다.
```anchor NatParamFour
inductive NatParam (n : Nat) : Nat → Type u where
  | five : NatParam 4 5
```
```anchorError NatParamFour
Mismatched inductive type parameter in
  NatParam 4 5
The provided argument
  4
is not definitionally equal to the expected parameter
  n

Note: The value of parameter `n` must be fixed throughout the inductive declaration. Consider making this parameter an index if it must vary.
```
제안대로 {anchorName NatParam}`n`을 쓰면 Lean이 선언을 받아들인다.

```anchor NatParam
inductive NatParam (n : Nat) : Nat → Type u where
  | five : NatParam n 5
```




이 실험에서 어떤 결론을 내릴 수 있을까? 매개변수와 인덱스의 규칙을 정리해 보자.
 1. 모든 생성자의 타입에서 매개변수를 동일하게 써야 한다.
 2. 모든 매개변수는 모든 인덱스보다 앞에 와야 한다.
 3. 정의하려는 데이터 타입의 유니버스 수준은 매개변수 중 가장 높은 수준 이상이어야 하고, 인덱스 중 가장 높은 수준보다는 엄격히 커야 한다.
 4. 콜론 앞에 이름을 붙여 쓴 인수는 항상 매개변수이고 콜론 뒤에 쓴 인수는 대개 인덱스다. 다만 콜론 뒤에 있더라도 모든 생성자에서 일관되게 쓰이고 앞에 다른 인덱스가 없으면 Lean은 그 쓰임새를 보고 매개변수로 판단할 수 있다.

확신이 서지 않으면 Lean 명령 {kw}`#print`로 데이터 타입의 인수 중 몇 개가 매개변수인지 확인할 수 있다. 예를 들어 {anchorTerm printVect}`Vect`에는 매개변수가 하나라고 나온다.
```anchor printVect
#print Vect
```
```anchorInfo printVect
inductive Vect.{u} : Type u → Nat → Type u
number of parameters: 1
constructors:
Vect.nil : {α : Type u} → Vect α 0
Vect.cons : {α : Type u} → {n : Nat} → α → Vect α n → Vect α (n + 1)
```

데이터 타입의 인수 순서를 정할 때는 어떤 인수를 매개변수로 두고 어떤 인수를 인덱스로 둘지 생각해 보자. 가능한 한 많은 인수를 매개변수로 두면 유니버스 수준이 필요 이상으로 높아지지 않아 복잡한 프로그램의 타입 검사가 수월해질 수 있다. 한 가지 방법은 인수 목록에서 모든 매개변수를 모든 인덱스 앞에 놓는 것이다.

또한 Lean이 쓰임새를 보고 콜론 뒤의 인수가 매개변수임을 알아낼 수 있더라도 매개변수에는 이름을 명시하는 편이 좋다. 그래야 독자에게 의도가 분명하게 드러나고, 실수로 생성자마다 다르게 쓰면 Lean이 오류를 알려 준다.
