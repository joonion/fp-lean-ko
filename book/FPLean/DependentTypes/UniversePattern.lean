module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.DependentTypes.Finite"

#doc (Manual) "유니버스 설계 패턴" =>
%%%
tag := "universe-pattern"
file := "The-Universe-Design-Pattern"
%%%

Lean에서 {anchorTerm sundries}`Type`, {anchorTerm sundries}`Type 3`, {anchorTerm sundries}`Prop`처럼 다른 타입을 분류하는 타입을 유니버스라고 한다. _유니버스_라는 말은 설계 패턴의 이름이기도 하다. 이 패턴에서는 Lean 타입 중 일부를 데이터 타입으로 표현하고, 함수로 그 데이터 타입의 각 생성자를 실제 타입으로 바꾼다. 이 데이터 타입의 값 하나하나를 해당 타입의 *타입 코드*(code)라고 한다.

이 패턴으로 구현한 유니버스도 Lean의 내장 유니버스처럼 사용 가능한 타입의 모음을 기술하는 타입이다. 다만 그 방법이 다르다. Lean에는 {anchorTerm sundries}`Type`, {anchorTerm sundries}`Type 3`, {anchorTerm sundries}`Prop`처럼 다른 타입들을 직접 분류하는 타입이 있다. 이런 방식을 {termAnchor "--tech-term-universes-___-la-Russell"}[]{deftech (key := "universes à la Russell")}[*러셀 방식 유니버스*](universes à la Russell)라고 한다. 이 절에서 정의할 사용자 정의 유니버스에서는 대상이 되는 타입을 모두 _데이터_로 표현하고, 이 코드를 실제 타입으로 해석하는 함수를 명시적으로 둔다. 이런 방식은 {termAnchor "--tech-term-universes-___-la-Tarski"}[]{deftech (key := "universes à la Tarski")}[*타르스키 방식 유니버스*](universes à la Tarski)라고 한다. Lean처럼 의존 타입 이론에 기반한 언어는 거의 언제나 러셀 방식 유니버스를 쓰지만, 이런 언어에서 API를 설계할 때는 타르스키 방식 유니버스가 유용하다.

직접 유니버스를 정의하면 API에서 쓸 수 있는 타입을 미리 정해 닫힌 모음을 만들 수 있다. 모음이 닫혀 있으므로 타입 코드에 대한 재귀만으로도 그 유니버스 안의 _어떤_ 타입에서나 동작하는 프로그램을 작성할 수 있다. 예를 들어 다음 유니버스에는 {anchorName NatOrBool}`Nat`을 나타내는 코드 {anchorName NatOrBool}`nat`와 {anchorName NatOrBool}`Bool`을 나타내는 코드 {anchorName NatOrBool}`bool`가 있다.

```anchor NatOrBool
inductive NatOrBool where
  | nat | bool

abbrev NatOrBool.asType (code : NatOrBool) : Type :=
  match code with
  | .nat => Nat
  | .bool => Bool
```
{moduleName (module := Examples.DependentTypes)}`Vect`의 생성자에 패턴 매칭하면 기대하는 길이가 구체화되듯이, 코드에 패턴 매칭하면 타입이 구체화된다. 예를 들어 문자열을 읽어 이 유니버스의 타입에 해당하는 값으로 역직렬화하는 프로그램을 다음과 같이 쓸 수 있다.

```anchor decode
def decode (t : NatOrBool) (input : String) : Option t.asType :=
  match t with
  | .nat => input.toNat?
  | .bool =>
    match input with
    | "true" => some true
    | "false" => some false
    | _ => none
```
{anchorName decode}`t`에 의존적 패턴 매칭을 하면 기대하는 결과 타입 {anchorTerm decode}`t.asType`가 각각 {anchorTerm natOrBoolExamples}`NatOrBool.nat.asType`와 {anchorTerm natOrBoolExamples}`NatOrBool.bool.asType`로 구체화된다. 이들을 계산하면 실제 타입 {anchorName NatOrBool}`Nat`과 {anchorName NatOrBool}`Bool`이 나온다.

다른 데이터처럼 코드도 재귀적으로 정의할 수 있다. 다음 타입 {anchorName NestedPairs}`NestedPairs`는 자연수와 쌍을 임의로 중첩해 만든 타입을 나타낸다.

```anchor NestedPairs
inductive NestedPairs where
  | nat : NestedPairs
  | pair : NestedPairs → NestedPairs → NestedPairs

abbrev NestedPairs.asType : NestedPairs → Type
  | .nat => Nat
  | .pair t1 t2 => asType t1 × asType t2
```
이 경우 해석 함수 {anchorName NestedPairs}`NestedPairs.asType`도 재귀적이다. 따라서 이 유니버스의 {anchorName NestedPairsbeq}`BEq`를 구현하려면 코드에 대한 재귀가 필요하다.

```anchor NestedPairsbeq
def NestedPairs.beq (t : NestedPairs) (x y : t.asType) : Bool :=
  match t with
  | .nat => x == y
  | .pair t1 t2 => beq t1 x.fst y.fst && beq t2 x.snd y.snd

instance {t : NestedPairs} : BEq t.asType where
  beq x y := t.beq x y
```

{anchorName beqNoCases}`NestedPairs` 유니버스에 속하는 모든 타입에는 이미 {anchorName beqNoCases}`BEq` 인스턴스가 있다. 하지만 인스턴스 선언에서 타입 클래스 탐색이 데이터 타입의 가능한 경우를 하나하나 확인해 주지는 않는다. {anchorName beqNoCases}`NestedPairs`에서처럼 경우가 무한히 많을 수도 있기 때문이다. 코드에 대한 재귀로 인스턴스를 찾는 방법을 Lean에 알려 주지 않고 바로 {anchorName beqNoCases}`BEq` 인스턴스를 쓰려고 하면 오류가 난다.
```anchor beqNoCases
instance {t : NestedPairs} : BEq t.asType where
  beq x y := x == y
```
```anchorError beqNoCases
failed to synthesize instance of type class
  BEq t.asType

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
오류 메시지의 {anchorName beqNoCases}`t`는 아직 정해지지 않은 {anchorName beqNoCases}`NestedPairs` 타입의 값을 나타낸다.

# 타입 클래스와 유니버스
%%%
tag := "type-classes-vs-universe-pattern"
%%%

타입 클래스를 쓰면 필요한 인터페이스를 구현한 타입은 얼마든지 API에 사용할 수 있다. 대부분의 경우에는 이 편이 바람직하다. API를 어디에 쓸지 미리 전부 예측하기는 어렵다. 타입 클래스를 쓰면 라이브러리 작성자가 처음에 예상하지 못한 타입에도 그 코드를 쉽게 쓸 수 있다.

반면 타르스키 방식 유니버스에서는 미리 정한 타입에만 API를 쓸 수 있다. 다음과 같은 상황에서 유용하다.
 * 어떤 타입을 받느냐에 따라 함수의 동작이 크게 달라져야 할 때. 타입 자체에는 패턴 매칭할 수 없지만 타입을 나타내는 코드에는 할 수 있다.
 * 외부 시스템이 받아들이는 데이터 타입에 본래 제약이 있어 그 이상의 유연성이 필요하지 않을 때.
 * 몇몇 연산을 구현하는 것 외에 타입이 만족해야 할 성질이 더 있을 때.

Java나 C#의 인터페이스가 유용한 상황에는 타입 클래스가 유용할 때가 많다. 한편 봉인 클래스(sealed class)를 쓸 법한 상황인데 일반 귀납적 데이터 타입을 쓰기 어렵다면 타르스키 방식 유니버스가 도움이 될 수 있다.

# 유한 타입의 유니버스
%%%
tag := "finite-type-universe"
%%%

API에서 허용하는 타입을 미리 정하면 어떤 타입에나 열려 있는 API에서는 불가능한 연산도 가능해진다. 예를 들어 보통 함수끼리는 같은지 비교할 수 없다. 두 함수가 같은 입력에 같은 출력을 돌려주면 같다고 보아야 한다. 이 조건을 검사하는 데에는 무한한 시간이 걸릴 수 있다. 타입이 {anchorTerm sundries}`Nat → Bool`인 두 함수를 비교하려면 모든 {anchorName sundries}`Nat` 값 하나하나에 대해 두 함수가 같은 {anchorName sundries}`Bool` 값을 반환하는지 확인해야 하기 때문이다.

달리 말해 무한 타입을 입력으로 받는 함수는 그 자체로 무한하다. 함수를 표로 보면 인수 타입이 무한할 때 모든 경우를 담으려면 행도 무한히 많아야 한다. 반면 유한 타입을 인수로 받는 함수는 표의 행 수가 유한하다. 따라서 가능한 인수를 모두 나열하고 각각에 두 함수를 적용한 뒤 결과를 비교하면 두 함수가 같은지 검사할 수 있다. 고차 함수끼리 비교하려면 주어진 타입의 함수를 모두 생성해야 한다. 이때는 인수 타입의 각 원소에 반환 타입의 각 원소를 대응시켜 보아야 하므로 반환 타입도 유한해야 한다. _빠른_ 방법은 아니지만 유한한 시간 안에 끝난다.

유한 타입을 나타내는 방법 하나는 유니버스를 정의하는 것이다.

```anchor Finite
inductive Finite where
  | unit : Finite
  | bool : Finite
  | pair : Finite → Finite → Finite
  | arr : Finite → Finite → Finite

abbrev Finite.asType : Finite → Type
  | .unit => Unit
  | .bool => Bool
  | .pair t1 t2 => asType t1 × asType t2
  | .arr dom cod => asType dom → asType cod
```
이 유니버스에서 생성자 {anchorName Finite}`arr`는 함수 타입을 나타낸다. 이름은 함수 타입의 화살표({anchorName Finite}`arr`ow)에서 왔다.

:::paragraph
이 유니버스의 값 두 개가 같은지 비교하는 과정은 {anchorName NestedPairs}`NestedPairs` 유니버스와 거의 같다. 중요한 차이는 {anchorName Finite}`arr`인 경우가 추가된다는 점이다. 이 경우 보조 함수 {anchorName FiniteAll}`Finite.enumerate`로 {anchorName FiniteBeq}`dom`이 나타내는 타입의 값을 모두 생성해, 가능한 모든 입력에서 두 함수가 같은 결과를 반환하는지 검사한다.

```anchor FiniteBeq
def Finite.beq (t : Finite) (x y : t.asType) : Bool :=
  match t with
  | .unit => true
  | .bool => x == y
  | .pair t1 t2 => beq t1 x.fst y.fst && beq t2 x.snd y.snd
  | .arr dom cod =>
    dom.enumerate.all fun arg => beq cod (x arg) (y arg)
```
표준 라이브러리 함수 {anchorName sundries}`List.all`은 주어진 함수가 리스트의 모든 원소에서 {anchorName sundries}`true`를 반환하는지 검사한다. 이 함수를 쓰면 불리언을 인수로 받는 함수들을 비교할 수 있다.
```anchor arrBoolBoolEq
#eval Finite.beq (.arr .bool .bool) (fun _ => true) (fun b => b == b)
```
```anchorInfo arrBoolBoolEq
true
```
표준 라이브러리의 함수들도 비교할 수 있다.
```anchor arrBoolBoolEq2
#eval Finite.beq (.arr .bool .bool) (fun _ => true) not
```
```anchorInfo arrBoolBoolEq2
false
```
함수 합성 같은 도구로 만든 함수도 비교할 수 있다.
```anchor arrBoolBoolEq3
#eval Finite.beq (.arr .bool .bool) id (not ∘ not)
```
```anchorInfo arrBoolBoolEq3
true
```
이는 {anchorName Finite}`Finite` 유니버스가 라이브러리 전용으로 흉내 낸 함수 타입이 아니라 Lean의 _실제_ 함수 타입을 코드로 나타내기 때문이다.
:::

{anchorName FiniteAll}`enumerate`도 {anchorName FiniteAll}`Finite`의 코드에 대한 재귀로 구현한다.
```anchor FiniteAll
  def Finite.enumerate (t : Finite) : List t.asType :=
    match t with
    | .unit => [()]
    | .bool => [true, false]
    | .pair t1 t2 => t1.enumerate.product t2.enumerate
    | .arr dom cod => dom.functions cod.enumerate
```
{anchorName Finite}`Unit`에는 값이 하나뿐이다. {anchorName Finite}`Bool`에서는 값이 {anchorName sundries}`true`와 {anchorName sundries}`false` 두 개다. 쌍에서는 {anchorName FiniteAll}`t1`이 나타내는 타입의 값들과 {anchorName FiniteAll}`t2`가 나타내는 타입의 값들의 데카르트 곱을 구해야 한다. 즉 {anchorName FiniteAll}`dom`에서 온 모든 값을 {anchorName FiniteAll}`cod`에서 온 모든 값과 하나씩 짝지어야 한다. 보조 함수 {anchorName ListProduct}`List.product`는 보통의 재귀 함수로 작성할 수도 있지만, 여기서는 항등 모나드에서 {kw}`for` 반복문을 써서 정의한다.

```anchor ListProduct
def List.product (xs : List α) (ys : List β) : List (α × β) := Id.run do
  let mut out : List (α × β) := []
  for x in xs do
    for y in ys do
      out := (x, y) :: out
  pure out.reverse
```
마지막으로 {anchorName FiniteAll}`Finite.enumerate`에서 함수 타입에 해당하는 경우는 보조 함수 {anchorName FiniteFunctionSigStart}`Finite.functions`에 맡긴다. 이 함수는 반환할 수 있는 값을 모두 담은 리스트를 인수로 받는다.

일반적으로 유한 타입에서 주어진 결과값들로 가는 모든 함수를 생성하는 일은 함수의 표를 모두 만드는 일로 생각할 수 있다. 함수 하나는 각 입력에 출력 하나를 대응시키므로 가능한 인수가 $`k`개이면 표에 $`k`개의 행이 있다. 각 행에 가능한 출력 $`n`개 중 하나를 고를 수 있으므로 생성할 수 있는 함수는 $`n ^ k`개다.

이번에도 유한 타입에서 주어진 값의 리스트로 가는 함수들을 생성할 때는 유한 타입을 나타내는 코드에 재귀를 쓴다.
```anchor FiniteFunctionSigStart
def Finite.functions
    (t : Finite)
    (results : List α) : List (t.asType → α) :=
  match t with
```

{anchorName Finite}`Unit`에서 출발하는 함수의 표에는 행이 하나뿐이다. 어떤 입력을 받았는지에 따라 결과를 달리할 여지가 없다. 따라서 가능한 입력 하나마다 함수 하나를 생성한다.

역자주: 원문은 이 대목을 ‘입력’이라고 설명한다. 아래 코드에서 순회하는 리스트는 가능한 결과값들의 목록이다. 유닛 타입의 입력은 하나뿐이므로, 가능한 결과값마다 그 값을 반환하는 상수 함수가 하나씩 생긴다.
```anchor FiniteFunctionUnit
| .unit =>
  results.map fun r =>
    fun () => r
```
가능한 결과값이 $`n`개이면 {anchorName sundries}`Bool`에서 출발하는 함수는 $`n^2`개다. {anchorTerm sundries}`Bool → α` 타입의 함수 하나는 {anchorName sundries}`Bool` 값에 따라 미리 정해진 {anchorName sundries}`α` 값 두 개 중 하나를 고르기 때문이다.
```anchor FiniteFunctionBool
| .bool =>
  (results.product results).map fun (r1, r2) =>
    fun
      | true => r1
      | false => r2
```
쌍을 인수로 받는 함수를 생성할 때는 커링을 활용할 수 있다. 쌍을 받는 함수를 첫 번째 원소를 받은 뒤 두 번째 원소를 기다리는 함수를 반환하는 함수로 바꾸면 된다. 그러면 이 경우에도 {anchorName FiniteFunctionSigStart}`Finite.functions`를 재귀 호출할 수 있다.
```anchor FiniteFunctionPair
| .pair t1 t2 =>
  let f1s := t1.functions <| t2.functions results
  f1s.map fun f =>
    fun (x, y) =>
      f x y
```

고차 함수를 생성하는 일은 조금 더 생각해야 한다. 고차 함수의 인수는 함수다. 이 인수로 받은 함수를 다른 함수와 구별할 단서는 입력에 따라 어떤 출력을 내는지다. 일반적으로 고차 함수는 가능한 모든 인수에 그 함수를 적용해 보고, 관찰한 결과에 따라 갖가지 방식으로 동작할 수 있다. 여기서 고차 함수를 만드는 방법을 얻는다.
 * 먼저 인수로 받을 함수에 넘길 수 있는 모든 인수를 리스트로 만든다.
 * 각 인수에 대해, 인수로 받은 함수를 그 값에 적용해 결과를 관찰한 뒤 취할 수 있는 모든 동작을 구성한다. {anchorName FiniteFunctionSigStart}`Finite.functions`와 나머지 인수에 대한 재귀를 이용하면 된다. 재귀 호출의 결과는 나머지 입력에 대한 관찰로 정해지는 함수들을 나타낸다. {anchorName FiniteFunctionSigStart}`Finite.functions`는 현재 입력에서 얻은 관찰 결과에 따라 그중 하나를 택하는 모든 방법을 구성한다.
 * 가능한 동작마다 고차 함수를 하나 만든다. 이 고차 함수는 인수로 받은 함수를 현재 입력에 적용하고, 관찰 결과에 대응하는 동작에 그 값을 넘긴다.
 * 재귀의 기저 경우에는 가능한 결과값마다 아무것도 관찰하지 않는 고차 함수 하나를 만든다. 이 함수는 인수로 받은 함수를 무시하고 해당 결과값을 그대로 반환한다.

이 재귀 함수를 곧바로 정의하면 Lean은 전체 함수가 종료함을 증명하지 못한다. 하지만 더 단순한 재귀 형태인 *오른쪽 접기*(right fold)를 쓰면 종료 검사기가 함수의 종료를 확인할 수 있다. 오른쪽 접기는 인수를 세 개 받는다. 리스트의 머리와 꼬리에 대한 재귀 결과를 결합하는 단계 함수, 리스트가 비었을 때 반환할 기본값, 처리할 리스트다. 그런 다음 리스트의 구조를 따라가며 사실상 각 {lit}`::`를 단계 함수 호출로 바꾸고 {lit}`[]`를 기본값으로 바꾼다.

```anchor foldr
def List.foldr (f : α → β → β) (default : β) : List α → β
  | []     => default
  | a :: l => f a (foldr f default l)
```
{anchorName foldrSum}`foldr`로 리스트에 든 {anchorName sundries}`Nat` 값들의 합을 구할 수 있다.
```anchorEvalSteps foldrSum
[1, 2, 3, 4, 5].foldr (· + ·) 0
===>
(1 :: 2 :: 3 :: 4 :: 5 :: []).foldr (· + ·) 0
===>
(1 + 2 + 3 + 4 + 5 + 0)
===>
15
```

{anchorName foldrSum}`foldr`를 쓰면 다음과 같이 고차 함수들을 만들 수 있다.
```anchor FiniteFunctionArr
    | .arr t1 t2 =>
      let args := t1.enumerate
      let base :=
        results.map fun r =>
          fun _ => r
      args.foldr
        (fun arg rest =>
          (t2.functions rest).map fun more =>
            fun f => more (f arg) f)
        base
```
{anchorName FiniteFunctions}`Finite.functions`의 전체 정의는 다음과 같다.
```anchor FiniteFunctions
def Finite.functions
    (t : Finite)
    (results : List α) : List (t.asType → α) :=
  match t with
| .unit =>
  results.map fun r =>
    fun () => r
| .bool =>
  (results.product results).map fun (r1, r2) =>
    fun
      | true => r1
      | false => r2
| .pair t1 t2 =>
  let f1s := t1.functions <| t2.functions results
  f1s.map fun f =>
    fun (x, y) =>
      f x y
    | .arr t1 t2 =>
      let args := t1.enumerate
      let base :=
        results.map fun r =>
          fun _ => r
      args.foldr
        (fun arg rest =>
          (t2.functions rest).map fun more =>
            fun f => more (f arg) f)
        base
```



{anchorName MutualStart}`Finite.enumerate`와 {anchorName FiniteFunctions}`Finite.functions`가 서로를 호출하므로 두 함수는 {kw}`mutual` 블록에 정의해야 한다. 따라서 {anchorName MutualStart}`Finite.enumerate` 정의 바로 앞에 {kw}`mutual` 키워드를 쓰고
```anchor MutualStart
mutual
  def Finite.enumerate (t : Finite) : List t.asType :=
    match t with
```
{anchorName FiniteFunctions}`Finite.functions` 정의가 끝난 바로 다음에 {kw}`end` 키워드를 쓴다.
```anchor MutualEnd
    | .arr t1 t2 =>
      let args := t1.enumerate
      let base :=
        results.map fun r =>
          fun _ => r
      args.foldr
        (fun arg rest =>
          (t2.functions rest).map fun more =>
            fun f => more (f arg) f)
        base
end
```

이 함수 비교 알고리즘은 그다지 실용적이지 않다. 검사할 경우의 수가 지수적으로 늘어난다. {anchorTerm lots}`((Bool × Bool) → Bool) → Bool`처럼 단순해 보이는 타입에도 서로 다른 함수가 {anchorInfoText nestedFunLength}`65536`개나 있다. 왜 이토록 많을까? 타입 $`T`의 값의 개수를 $`\left| T \right|`로 적고 앞의 논리를 적용하면 다음과 같다.
$$`\left| \left( \left( \mathtt{Bool} \times \mathtt{Bool} \right) \rightarrow \mathtt{Bool} \right) \rightarrow \mathtt{Bool} \right|`
이 값은 다음 식과 같고
$$`\left|\mathrm{Bool}\right|^{\left| \left( \mathtt{Bool} \times \mathtt{Bool} \right) \rightarrow \mathtt{Bool} \right| },`
이를 계산하면
$$`2^{2^{\left| \mathtt{Bool} \times \mathtt{Bool} \right| }},`
다시 다음 값을 얻는다.
$$`2^{2^4}`
즉 65536이다. 지수의 지수는 빠르게 커지고, 고차 함수의 수는 많다.


# 연습문제
%%%
tag := "universe-exercises"
%%%

 * {anchorName Finite}`Finite`의 코드가 나타내는 어느 타입의 값이든 문자열로 바꾸는 함수를 작성하라. 함수는 표로 나타내라.
 * {anchorName Finite}`Finite`와 {anchorName FiniteBeq}`Finite.beq`에 빈 타입 {anchorName sundries}`Empty`를 추가하라.
 * {anchorName Finite}`Finite`와 {anchorName FiniteBeq}`Finite.beq`에 {anchorName sundries}`Option`을 추가하라.
