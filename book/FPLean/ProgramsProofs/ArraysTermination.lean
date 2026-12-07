module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.ProgramsProofs.Arrays"

#doc (Manual) "배열과 종료성" =>
%%%
tag := "array-termination"
file := "Arrays-and-Termination"
%%%

효율적인 코드를 작성하려면 알맞은 자료구조를 골라야 한다. 연결 리스트가 제격인 경우도 있다. 예를 들어 여러 리스트가 같은 꼬리를 공유할 수 있다는 점이 중요한 응용 프로그램이 있다. 하지만 길이가 달라지는 데이터를 순서대로 저장할 때는 대개 배열이 더 알맞다. 원소를 저장하는 데 따르는 메모리 부담이 적고 메모리 접근의 지역성도 더 좋기 때문이다.

다만 배열에는 리스트에 비해 두 가지 단점이 있다.
 1. 패턴 매칭 대신 인덱스로 원소에 접근하므로 안전성을 유지하려면 {ref "props-proofs-indexing"}[증명 의무]가 생긴다.
 2. 배열 전체를 왼쪽에서 오른쪽으로 처리하는 반복문은 꼬리 재귀 함수이지만, 호출할 때마다 줄어드는 인수가 없다.

배열을 효과적으로 사용하려면 인덱스가 배열의 범위 안에 있다는 사실을 Lean에 증명할 수 있어야 한다. 또 인덱스가 배열의 크기에 가까워지면 프로그램이 결국 종료한다는 사실도 증명할 수 있어야 한다. 두 경우 모두 필요한 명제는 등식이 아니라 부등식이다.

# 부등식
%%%
tag := "inequality"
%%%

타입마다 순서를 정하는 방식이 다르므로 부등식은 {anchorName ordSugarClasses (module := Examples.Classes)}`LE`와 {anchorName ordSugarClasses (module := Examples.Classes)}`LT`라는 두 타입 클래스로 다룬다. {ref "equality-and-ordering"}[표준 타입 클래스] 절에서 본 표에는 이 클래스들과 연산자 표기가 어떻게 대응하는지 나와 있다.

:::table +header
*
  * 식
  * 표기를 풀어 쓴 식
  * 클래스 이름

*
  * {anchorTerm ltDesugar (module := Examples.Classes)}`x < y`
  * {anchorTerm ltDesugar (module := Examples.Classes)}`LT.lt x y`
  * {anchorName ordSugarClasses (module := Examples.Classes)}`LT`

*
  * {anchorTerm leDesugar (module := Examples.Classes)}`x ≤ y`
  * {anchorTerm leDesugar (module := Examples.Classes)}`LE.le x y`
  * {anchorName ordSugarClasses (module := Examples.Classes)}`LE`

*
  * {anchorTerm gtDesugar (module := Examples.Classes)}`x > y`
  * {anchorTerm gtDesugar (module := Examples.Classes)}`LT.lt y x`
  * {anchorName ordSugarClasses (module := Examples.Classes)}`LT`

*
  * {anchorTerm geDesugar (module := Examples.Classes)}`x ≥ y`
  * {anchorTerm geDesugar (module := Examples.Classes)}`LE.le y x`
  * {anchorName ordSugarClasses (module := Examples.Classes)}`LE`

:::

다시 말해 타입마다 {anchorTerm ltDesugar (module:=Examples.Classes)}`<`와 {anchorTerm leDesugar (module:=Examples.Classes)}`≤` 연산자의 의미를 지정할 수 있고, {anchorTerm gtDesugar (module:=Examples.Classes)}`>`와 {anchorTerm geDesugar (module:=Examples.Classes)}`≥`의 의미는 {anchorTerm ltDesugar (module:=Examples.Classes)}`<`와 {anchorTerm leDesugar (module:=Examples.Classes)}`≤`에서 정해진다. {anchorName ordSugarClasses (module := Examples.Classes)}`LT`와 {anchorName ordSugarClasses (module := Examples.Classes)}`LE`의 메서드가 반환하는 것은 {anchorName CoeBoolProp (module:=Examples.Classes)}`Bool` 값이 아니라 명제다.

```anchor less
class LE (α : Type u) where
  le : α → α → Prop

class LT (α : Type u) where
  lt : α → α → Prop
```

{anchorName LENat}`Nat`에 대한 {anchorName LENat}`LE` 인스턴스는 {anchorName LENat}`Nat.le`를 사용한다.

```anchor LENat
instance : LE Nat where
  le := Nat.le
```
{anchorName LENat}`Nat.le`를 정의하려면 아직 살펴보지 않은 Lean의 기능이 하나 필요하다. 이 관계는 귀납적으로 정의한다.

## 귀납적으로 정의한 명제, 술어, 관계
%%%
tag := "inductive-props"
%%%

{anchorName LENat}`Nat.le`는 _귀납적으로 정의한 관계_다. {kw}`inductive`로 새 데이터 타입을 정의하듯이 새 명제도 정의할 수 있다. 인수를 받는 명제를 _술어_(predicate)라고 한다. 술어는 어떤 인수에서는 참이고 다른 인수에서는 거짓일 수 있다. 인수를 여러 개 받는 명제를 _관계_(relation)라고 한다.

귀납적으로 정의한 명제에서 각 생성자는 그 명제를 증명하는 방법 하나에 해당한다. 즉 명제의 선언에 그 명제가 참이라는 증거가 어떤 형태를 취할 수 있는지 나타난다. 인수가 없고 생성자가 하나뿐인 명제라면 아주 쉽게 증명할 수 있다.

```anchor EasyToProve
inductive EasyToProve : Prop where
  | heresTheProof : EasyToProve
```
생성자를 쓰기만 하면 증명이 끝난다.

```anchor fairlyEasy
theorem fairlyEasy : EasyToProve := by
  constructor
```
실제로 언제든 쉽게 증명할 수 있어야 하는 명제 {anchorName True}`True`도 {anchorName EasyToProve}`EasyToProve`와 똑같은 방식으로 정의된다.

```anchor True
inductive True : Prop where
  | intro : True
```

인수 없이 귀납적으로 정의한 명제는 귀납적으로 정의한 데이터 타입만큼 흥미롭지 않다. 데이터는 값 자체가 중요하기 때문이다. 자연수 {anchorTerm IsThree}`3`은 {lit}`35`와 다르다. 피자 세 판을 주문했는데 30분 뒤에 서른다섯 판이 배달된다면 반가울 리 없다. 명제의 생성자는 그 명제가 참일 수 있는 여러 방법을 나타내지만, 일단 증명하고 나면 _어느_ 생성자를 썼는지 알 필요가 없다. {anchorTerm IsThree}`Prop` 유니버스에서 귀납적으로 정의한 타입 가운데 눈여겨볼 만한 것들이 대부분 인수를 받는 것도 이 때문이다.

:::paragraph
귀납적으로 정의한 술어 {anchorName IsThree}`IsThree`는 인수가 3이라는 명제다.

```anchor IsThree
inductive IsThree : Nat → Prop where
  | isThree : IsThree 3
```
이때 쓰는 원리는 {ref "column-pointers"}[{moduleName (module := Examples.DependentTypes.DB)}`HasCol` 같은 인덱스를 갖는 타입족]을 정의할 때와 같다. 다만 여기서 얻는 것은 데이터로 사용할 타입이 아니라 증명할 수 있는 명제다.
:::

이 술어로 3이 실제로 3이라는 사실을 증명할 수 있다.

```anchor threeIsThree
theorem three_is_three : IsThree 3 := by
  constructor
```
마찬가지로 {anchorName IsFive}`IsFive`는 인수가 {anchorTerm IsFive}`5`라는 명제를 나타내는 술어다.

```anchor IsFive
inductive IsFive : Nat → Prop where
  | isFive : IsFive 5
```

어떤 수가 3이면 그 수에 2를 더한 결과는 5여야 한다. 이를 정리로 서술하면 다음과 같다.
```anchor threePlusTwoFive0
theorem three_plus_two_five : IsThree n → IsFive (n + 2) := by
  skip
```
목표는 함수 타입이다.
```anchorError threePlusTwoFive0
unsolved goals
n : Nat
⊢ IsThree n → IsFive (n + 2)
```
그러므로 {anchorTerm threePlusTwoFive1}`intro` 택틱으로 인수를 가정으로 도입할 수 있다.
```anchor threePlusTwoFive1
theorem three_plus_two_five : IsThree n → IsFive (n + 2) := by
  intro three
```
```anchorError threePlusTwoFive1
unsolved goals
n : Nat
three : IsThree n
⊢ IsFive (n + 2)
```
{anchorName threePlusTwoFive1a}`n`이 3이라는 가정이 있으니 {anchorName threePlusTwoFive1a}`IsFive`의 생성자로 증명을 마무리할 수 있을 것 같다.
```anchor threePlusTwoFive1a
theorem three_plus_two_five : IsThree n → IsFive (n + 2) := by
  intro three
  constructor
```
하지만 실제로는 오류가 발생한다.
```anchorError threePlusTwoFive1a
Tactic `constructor` failed: no applicable constructor found

n : Nat
three : IsThree n
⊢ IsFive (n + 2)
```
{anchorTerm threePlusTwoFive2}`n + 2`와 {anchorTerm IsFive}`5`가 정의상 같지 않기 때문이다. 보통의 함수 정의라면 가정 {anchorName threePlusTwoFive2}`three`에 대해 의존 패턴 매칭을 수행해 {anchorName threePlusTwoFive2}`n`을 {anchorTerm threeIsThree}`3`으로 구체화할 수 있다. 택틱에서 의존 패턴 매칭에 해당하는 것은 {anchorTerm threePlusTwoFive2}`cases`다. 구문은 {kw}`induction`과 비슷하다.
```anchor threePlusTwoFive2
theorem three_plus_two_five : IsThree n → IsFive (n + 2) := by
  intro three
  cases three with
  | isThree => skip
```
이제 남은 경우에는 {anchorName threePlusTwoFive2}`n`이 {anchorTerm IsThree}`3`으로 구체화되어 있다.
```anchorError threePlusTwoFive2
unsolved goals
case isThree
⊢ IsFive (3 + 2)
```
{anchorTerm various}`3 + 2`는 정의상 {anchorTerm IsFive}`5`와 같으므로 이제 생성자를 적용할 수 있다.

```anchor threePlusTwoFive3
theorem three_plus_two_five : IsThree n → IsFive (n + 2) := by
  intro three
  cases three with
  | isThree => constructor
```

항상 거짓인 표준 명제 {anchorName various}`False`에는 생성자가 없으므로 그 증거를 직접 제시할 수 없다. {anchorName various}`False`의 증거는 가정 자체가 불가능할 때에만 얻을 수 있다. 타입 시스템이 도달할 수 없다고 판정하는 코드에 {kw}`nomatch`를 쓰는 것과 비슷하다. {ref "connectives"}[증명을 처음 다룬 막간]에서 살펴보았듯이 부정 {anchorTerm various}`Not A`는 {anchorTerm various}`A → False`의 약칭이다. {anchorTerm various}`Not A`는 {anchorTerm various}`¬A`로도 쓴다.

4는 3이 아니다.
```anchor fourNotThree0
theorem four_is_not_three : ¬ IsThree 4 := by
  skip
```
처음 증명 목표에는 {anchorName fourNotThree1}`Not`이 들어 있다.
```anchorError fourNotThree0
unsolved goals
⊢ ¬IsThree 4
```
{anchorTerm fourNotThree1}`unfold`로 정의를 펼치면 실제로는 함수 타입임이 드러난다.
```anchor fourNotThree1
theorem four_is_not_three : ¬ IsThree 4 := by
  unfold Not
```
```anchorError fourNotThree1
unsolved goals
⊢ IsThree 4 → False
```
목표가 함수 타입이므로 {anchorTerm fourNotThree2}`intro`로 인수를 가정으로 도입할 수 있다. {anchorTerm fourNotThree2}`intro`가 알아서 {anchorName fourNotThree1}`Not`의 정의를 펼칠 수 있으므로 {anchorTerm fourNotThree1}`unfold`를 남겨 둘 필요는 없다.
```anchor fourNotThree2
theorem four_is_not_three : ¬ IsThree 4 := by
  intro h
```
```anchorError fourNotThree2
unsolved goals
h : IsThree 4
⊢ False
```
이 증명에서는 {anchorTerm fourNotThreeDone}`cases` 택틱이 목표를 즉시 해결한다.

```anchor fourNotThreeDone
theorem four_is_not_three : ¬ IsThree 4 := by
  intro h
  cases h
```
{anchorTerm otherEx (module:=Examples.DependentTypes)}`Vect String 2`에 대해 패턴 매칭을 할 때 {anchorName otherEx (module:=Examples.DependentTypes)}`Vect.nil`에 해당하는 경우를 쓸 필요가 없듯이, {anchorTerm fourNotThreeDone}`IsThree 4`를 경우별로 나누어 증명할 때도 {anchorName IsThree}`isThree`에 해당하는 경우는 필요 없다.

## 자연수의 부등식
%%%
tag := "inequality-of-natural-numbers"
%%%

{anchorName NatLe}`Nat.le`의 정의에는 매개변수 하나와 인덱스 하나가 있다.

```anchor NatLe
inductive Nat.le (n : Nat) : Nat → Prop
  | refl : Nat.le n n
  | step : Nat.le n m → Nat.le n (m + 1)
```
매개변수 {anchorName NatLe}`n`은 두 수 가운데 작은 쪽이며, 인덱스는 {anchorName NatLe}`n`보다 크거나 같아야 하는 수다. 두 수가 같을 때는 {anchorName NatLe}`refl` 생성자를 쓰고, 인덱스가 {anchorName NatLe}`n`보다 클 때는 {anchorName NatLe}`step` 생성자를 쓴다.

증거라는 관점에서 보면 $`n \leq k`를 증명하는 일은 $`n + d = m`을 만족하는 수 $`d`를 찾는 일이다. Lean에서는 {anchorName leNames}`Nat.le.refl` 생성자를 {anchorName leNames}`Nat.le.step` 생성자 $`d`개로 감싸서 이 증명을 구성한다. {anchorName NatLe}`step` 생성자 하나마다 인덱스가 1만큼 커지므로 {anchorName NatLe}`step` 생성자를 $`d`개 쓰면 큰 쪽의 수에 $`d`가 더해진다. 예를 들어 4가 7 이하라는 증거는 {anchorName NatLe}`refl`을 {anchorName NatLe}`step` 세 개로 감싼 것이다.

역자주: 원문에서 첫 부등식의 우변과 바로 다음 등식의 우변은 서로 다른 문자로 적혀 있다. 두 문자는 같은 자연수를 가리킨다.

```anchor four_le_seven
theorem four_le_seven : 4 ≤ 7 :=
  open Nat.le in
  step (step (step refl))
```

엄격한 부등 관계는 왼쪽 수에 1을 더해서 정의한다.

```anchor NatLt
def Nat.lt (n m : Nat) : Prop :=
  Nat.le (n + 1) m

instance : LT Nat where
  lt := Nat.lt
```
4가 7보다 작다는 증거는 {anchorName four_lt_seven}`refl`을 {anchorName four_lt_seven}`step` 두 개로 감싼 것이다.

```anchor four_lt_seven
theorem four_lt_seven : 4 < 7 :=
  open Nat.le in
  step (step refl)
```
{anchorTerm four_lt_seven}`4 < 7`과 {anchorTerm four_lt_seven_alt}`5 ≤ 7`가 동등하기 때문이다.

# 종료성 증명
%%%
tag := "proving-termination"
%%%

{anchorName ArrayMap}`Array.map`은 입력 배열의 각 원소에 함수를 적용한 결과로 새 배열을 만든다. 이를 꼬리 재귀로 작성할 때도 익숙한 방식을 쓴다. 출력 배열을 누산기로 전달하는 보조 함수를 만들고 빈 배열을 초깃값으로 준다. 이 보조 함수는 입력 배열에서 현재 위치를 가리키는 인수도 하나 받는다. 이 인덱스의 초깃값은 {anchorTerm ArrayMap}`0`이다.

```anchor ArrayMap
def Array.map (f : α → β) (arr : Array α) : Array β :=
  arrayMapHelper f arr Array.empty 0
```

보조 함수는 반복할 때마다 인덱스가 여전히 범위 안에 있는지 확인해야 한다. 범위 안이라면 변환한 원소를 누산기 끝에 추가하고 인덱스를 {anchorTerm mapHelperIndexIssue}`1`만큼 늘려 반복한다. 범위를 벗어나면 종료하고 누산기를 반환한다. 다음과 같이 처음 구현해 보면 Lean이 배열 인덱스의 유효성을 증명하지 못해 오류가 발생한다.
```anchor mapHelperIndexIssue
def arrayMapHelper (f : α → β) (arr : Array α)
    (soFar : Array β) (i : Nat) : Array β :=
  if i < arr.size then
    arrayMapHelper f arr (soFar.push (f arr[i])) (i + 1)
  else soFar
```
```anchorError mapHelperIndexIssue
failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
α : Type ?u.1811
β : Type ?u.1814
f : α → β
arr : Array α
soFar : Array β
i : Nat
⊢ i < arr.size
```
그런데 조건식은 인덱스가 유효하기 위해 필요한 조건, 곧 {anchorTerm arrayMapHelperTermIssue}`i < arr.size`를 이미 검사한다. {kw}`if`에 이름을 붙이면 배열 인덱싱 택틱에서 사용할 수 있는 가정이 추가되어 문제가 해결된다.

```anchor arrayMapHelperTermIssue
def arrayMapHelper (f : α → β) (arr : Array α)
    (soFar : Array β) (i : Nat) : Array β :=
  if inBounds : i < arr.size then
    arrayMapHelper f arr (soFar.push (f arr[i])) (i + 1)
  else soFar
```
수정한 프로그램에서 재귀 호출의 인수는 입력값의 생성자에서 꺼낸 인수가 아니다. 오히려 누산기와 인덱스가 모두 커진다. 그래도 Lean은 이 프로그램을 받아들인다.

내부적으로 Lean의 자동 증명 기능이 종료성 증명을 구성하기 때문이다. 그 증명을 직접 재구성해 보면 Lean이 자동으로 판별하지 못하는 경우도 이해하기 쉽다.

{anchorName arrayMapHelperTermIssue}`arrayMapHelper`는 왜 종료할까? 반복할 때마다 인덱스 {anchorName arrayMapHelperTermIssue}`i`가 배열 {anchorName arrayMapHelperTermIssue}`arr`의 범위 안에 있는지 확인한다. 범위 안이면 {anchorName arrayMapHelperTermIssue}`i`를 1만큼 늘리고 다시 반복한다. 그렇지 않으면 종료한다. {anchorTerm arrayMapHelperTermIssue}`arr.size`가 유한하므로 {anchorName arrayMapHelperTermIssue}`i`를 늘릴 수 있는 횟수도 유한하다. 호출할 때마다 줄어드는 인수는 없어도 {anchorTerm ArrayMapHelperOk}`arr.size - i`는 0을 향해 줄어든다.

재귀 호출마다 줄어드는 값을 _종료성 척도_(measure)라고 한다. 정의 끝에 {kw}`termination_by` 절을 붙이면 종료성 척도로 사용할 식을 Lean에 지정할 수 있다. {anchorName ArrayMapHelperOk}`arrayMapHelper`의 척도를 명시하면 다음과 같다.

```anchor ArrayMapHelperOk
def arrayMapHelper (f : α → β) (arr : Array α)
    (soFar : Array β) (i : Nat) : Array β :=
  if inBounds : i < arr.size then
    arrayMapHelper f arr (soFar.push (f arr[i])) (i + 1)
  else soFar
termination_by arr.size - i
```

비슷한 종료성 증명으로 {anchorName ArrayFind}`Array.find`를 작성할 수 있다. 이 함수는 배열에서 주어진 불리언 함수가 참을 반환하는 첫 원소를 찾아 원소와 인덱스를 함께 반환한다.

```anchor ArrayFind
def Array.find (arr : Array α) (p : α → Bool) :
    Option (Nat × α) :=
  findHelper arr p 0
```
이번에도 {lit}`i`가 커질수록 {lit}`arr.size - i`가 줄어들기 때문에 보조 함수가 종료한다.

```anchor ArrayFindHelper
def findHelper (arr : Array α) (p : α → Bool)
    (i : Nat) : Option (Nat × α) :=
  if h : i < arr.size then
    let x := arr[i]
    if p x then
      some (i, x)
    else findHelper arr p (i + 1)
  else none
```

{kw}`termination_by`에 물음표를 붙여 {kw}`termination_by?`로 쓰면 Lean이 선택한 척도를 보여 준다. {lit}`[apply]`를 클릭하면 {kw}`termination_by?`가 제안된 척도로 바뀐다.
```anchor ArrayFindHelperSugg
def findHelper (arr : Array α) (p : α → Bool)
    (i : Nat) : Option (Nat × α) :=
  if h : i < arr.size then
    let x := arr[i]
    if p x then
      some (i, x)
    else findHelper arr p (i + 1)
  else none
termination_by?
```
```anchorInfo ArrayFindHelperSugg
Try this:
  [apply] termination_by arr.size - i
```

종료성을 보이는 논증이 언제나 이렇게 간단하지는 않다. 그래도 함수의 인수로부터 매 호출마다 감소하는 식을 찾는다는 기본 구조는 모든 종료성 증명에 나타난다. 함수가 왜 종료하는지 알아내는 데 창의성이 필요할 때도 있고, 척도가 정말로 감소한다는 사실을 Lean에 납득시키기 위해 별도의 증명이 필요할 때도 있다.



# 연습문제
%%%
tag := "array-termination-exercises"
%%%

 * 누산기를 전달하는 꼬리 재귀 함수와 {kw}`termination_by` 절을 사용해 배열의 {anchorTerm ForMArr}`ForM m (Array α)` 인스턴스를 구현하라.
 * 항등 모나드의 {kw}`for`{lit}` ... `{kw}`in`{lit}` ...` 반복문으로 {anchorName ArrayMap}`Array.map`, {anchorName ArrayFind}`Array.find`, {anchorName ForMArr}`ForM` 인스턴스를 다시 구현하고 코드를 비교하라.
 * 항등 모나드의 {kw}`for`{lit}` ... `{kw}`in`{lit}` ...` 반복문으로 배열 뒤집기를 다시 구현하라. 꼬리 재귀 함수와 비교하라.
