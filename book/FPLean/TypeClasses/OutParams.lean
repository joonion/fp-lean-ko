module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "인스턴스 탐색 제어하기" =>
%%%
file := "Controlling-Instance-Search"
tag := "out-params"
%%%

{moduleName}`Add` 클래스의 인스턴스만 있으면 {moduleName}`Pos` 타입의 두 식을 간편하게 더해 새 {moduleName}`Pos` 값을 얻을 수 있다.
하지만 두 인수의 타입이 달라도 되는 *이종 오버로딩*(heterogeneous overloading)을 허용하면 연산자를 더 유연하게 쓸 수 있다.
예를 들어 {moduleName}`Nat`과 {moduleName}`Pos`를 더하든 {moduleName}`Pos`와 {moduleName}`Nat`을 더하든 결과는 항상 {moduleName}`Pos`이다.

```anchor addNatPos
def addNatPos : Nat → Pos → Pos
  | 0, p => p
  | n + 1, p => Pos.succ (addNatPos n p)

def addPosNat : Pos → Nat → Pos
  | p, 0 => p
  | p, n + 1 => Pos.succ (addPosNat p n)
```
이 함수들로 자연수와 양수를 더할 수 있다. 하지만 {moduleName}`Add` 타입 클래스에서는 {moduleName}`add`의 두 인수 타입이 같아야 하므로 이 함수들을 쓸 수 없다.

# 이종 오버로딩
%%%
tag := "heterogeneous-operators"
%%%

{ref "overloaded-addition"}[덧셈 오버로딩] 절에서 보았듯이 Lean은 서로 다른 타입끼리의 덧셈을 오버로딩할 수 있도록 {anchorName chapterIntro}`HAdd` 타입 클래스를 제공한다.
{anchorName chapterIntro}`HAdd`는 두 인수의 타입과 반환 타입, 이렇게 세 타입을 매개변수로 받는다.
{anchorTerm haddInsts}`HAdd Nat Pos Pos`과 {anchorTerm haddInsts}`HAdd Pos Nat Pos` 인스턴스를 정의하면 두 타입을 섞어서도 일반 덧셈 표기를 쓸 수 있다.

```anchor haddInsts
instance : HAdd Nat Pos Pos where
  hAdd := addNatPos

instance : HAdd Pos Nat Pos where
  hAdd := addPosNat
```
이 두 인스턴스가 있으면 다음 예제가 동작한다.
```anchor posNatEx
#eval (3 : Pos) + (5 : Nat)
```
```anchorInfo posNatEx
8
```
```anchor natPosEx
#eval (3 : Nat) + (5 : Pos)
```
```anchorInfo natPosEx
8
```

:::paragraph
{anchorName chapterIntro}`HAdd` 타입 클래스의 정의는 다음 {moduleName}`HPlus`의 정의와 매우 비슷하다. 그에 대응하는 인스턴스도 함께 정의해 보자.

```anchor HPlus
class HPlus (α : Type) (β : Type) (γ : Type) where
  hPlus : α → β → γ
```

```anchor HPlusInstances
instance : HPlus Nat Pos Pos where
  hPlus := addNatPos

instance : HPlus Pos Nat Pos where
  hPlus := addPosNat
```
하지만 {moduleName}`HPlus`의 인스턴스는 {anchorName chapterIntro}`HAdd`의 인스턴스만큼 유용하지 않다. {kw}`#eval`로 사용하려 하면 오류가 난다.
```anchor hPlusOops
#eval toString (HPlus.hPlus (3 : Pos) (5 : Nat))
```
```anchorError hPlusOops
typeclass instance problem is stuck
  HPlus Pos Nat ?m.6

Note: Lean will not try to resolve this typeclass instance problem because the third type argument to `HPlus` is a metavariable. This argument must be fully determined before Lean will try to resolve the typeclass.

Hint: Adding type annotations and supplying implicit arguments to functions can give Lean more information for typeclass resolution. For example, if you have a variable `x` that you intend to be a `Nat`, but Lean reports it as having an unresolved type like `?m`, replacing `x` with `(x : Nat)` can get typeclass resolution un-stuck.
```
오류 메시지를 보면 타입에 메타변수가 있는데 Lean이 그 값을 정할 방법이 없다는 것을 알 수 있다.
:::

{ref "polymorphism"}[다형성을 처음 소개한 절]에서 살펴보았듯이 메타변수는 Lean이 추론하지 못해 아직 모르는 프로그램의 한 부분을 나타낸다.
{kw}`#eval` 뒤에 식을 쓰면 Lean은 그 타입을 자동으로 알아내려 한다. 이번에는 그럴 수 없었다.
{anchorName HPlusInstances}`HPlus`의 세 번째 타입 매개변수를 몰라 인스턴스 탐색을 수행할 수 없는데, 식의 타입을 알아낼 방법은 인스턴스 탐색뿐이기 때문이다.
즉 이 식의 타입이 {moduleName}`Pos`여야만 {anchorTerm HPlusInstances}`HPlus Pos Nat Pos` 인스턴스를 적용할 수 있는데, 프로그램에서 이 타입을 가리키는 단서는 인스턴스 자체밖에 없다.

한 가지 해법은 식 전체에 타입을 명시해 세 타입을 모두 알려 주는 것이다.
```anchor hPlusLotsaTypes
#eval (HPlus.hPlus (3 : Pos) (5 : Nat) : Pos)
```
```anchorInfo hPlusLotsaTypes
8
```
하지만 양수 라이브러리를 쓰는 사람에게 이 방법은 그리 편하지 않다.


# 출력 매개변수
%%%
tag := "output-parameters"
%%%

{anchorName HPlus}`γ`를 *출력 매개변수*(output parameter)로 선언해도 문제를 해결할 수 있다.
타입 클래스의 매개변수는 대부분 탐색 알고리즘의 입력이다. 즉, 어느 인스턴스를 선택할지 정하는 데 쓰는 *입력 매개변수*(input parameter)다.
예를 들어 {moduleName}`OfNat` 인스턴스를 찾을 때는 타입과 자연수를 모두 사용해 자연수 리터럴의 해석을 고른다.
하지만 어떤 때는 아직 모르는 타입 매개변수가 있어도 탐색을 시작하고, 그 과정에서 찾은 인스턴스로 메타변수의 값을 정하는 편이 편리하다.
탐색을 시작할 때 몰라도 되는 매개변수는 탐색의 출력이다. {moduleName}`outParam`로 이를 선언한다.

```anchor HPlusOut
class HPlus (α : Type) (β : Type) (γ : outParam Type) where
  hPlus : α → β → γ
```

이렇게 출력 매개변수를 지정하면 {anchorName HPlusOut}`γ`를 미리 몰라도 인스턴스를 선택할 수 있다. 다음 예를 보자.
```anchor hPlusWorks
#eval HPlus.hPlus (3 : Pos) (5 : Nat)
```
```anchorInfo hPlusWorks
8
```

출력 매개변수로 일종의 함수를 정의한다고 생각하면 이해하기 쉽다.
출력 매개변수가 하나라도 있는 타입 클래스의 인스턴스는 입력에서 출력을 어떻게 정할지 Lean에 알려 준다.
필요하면 재귀적으로 인스턴스를 찾는 이 과정에서 단순한 오버로딩보다 많은 일을 할 수 있다.
출력 매개변수가 프로그램에 나오는 다른 타입을 결정할 수 있고, 인스턴스 탐색은 여러 하위 인스턴스를 조립해 그 타입의 프로그램을 만들어 낼 수 있다.

# 기본 인스턴스
%%%
tag := "default-instances"
%%%

어떤 매개변수를 입력으로 삼고 어떤 것을 출력으로 삼느냐에 따라 Lean이 인스턴스 탐색을 시작할 조건이 달라진다.
보통은 입력을 모두 알아야 탐색을 시작한다.
하지만 출력 매개변수만으로는 부족해서 입력을 일부 모르는 상태에서도 탐색해야 할 때가 있다.
Python이나 Kotlin에서 선택적 인수에 기본값을 주는 것과 다소 비슷하다. 여기서 선택하는 것은 기본 _타입_이다.

*기본 인스턴스*(default instance)는 _입력을 전부 알지 못해도_ 탐색에 쓸 수 있는 인스턴스다.
이 경우 적용할 수 있는 기본 인스턴스가 있으면 Lean이 사용한다.
그래서 알 수 없는 타입이나 메타변수 때문에 오류가 났을 프로그램이 타입 검사를 통과하기도 한다.
한편 어떤 인스턴스를 선택할지 예측하기 어려워질 수도 있다.
특히 원하지 않은 기본 인스턴스를 선택하면 식의 타입이 예상과 달라지고, 그 결과 프로그램의 엉뚱한 곳에서 이해하기 어려운 타입 오류가 날 수 있다.
기본 인스턴스는 쓸 곳을 신중하게 골라야 한다!

기본 인스턴스가 유용한 예로 {moduleName}`Add` 인스턴스에서 얻을 수 있는 {anchorName HPlusOut}`HPlus` 인스턴스가 있다.
보통의 덧셈은 두 인수의 타입과 결과 타입이 모두 같은 이종 덧셈의 특수한 경우다.
이를 다음 인스턴스로 구현할 수 있다.

```anchor notDefaultAdd
instance [Add α] : HPlus α α α where
  hPlus := Add.add
```
이제 {anchorName notDefaultAdd}`hPlus`는 {moduleName}`Nat`처럼 덧셈을 정의한 모든 타입에서 쓸 수 있다.
```anchor hPlusNatNat
#eval HPlus.hPlus (3 : Nat) (5 : Nat)
```
```anchorInfo hPlusNatNat
8
```

다만 이 인스턴스는 두 인수의 타입을 모두 아는 경우에만 쓰인다. 예를 들어
```anchor plusFiveThree
#check HPlus.hPlus (5 : Nat) (3 : Nat)
```
다음 타입이 나오는데,
```anchorInfo plusFiveThree
HPlus.hPlus 5 3 : Nat
```
이는 예상한 결과다. 하지만 다음 식에서는
```anchor plusFiveMeta
#check HPlus.hPlus (5 : Nat)
```
메타변수가 두 개 들어 있는 타입이 나온다. 하나는 남은 인수의 타입이고 다른 하나는 반환 타입이다.
```anchorInfo plusFiveMeta
HPlus.hPlus 5 : ?m.15752 → ?m.15754
```

덧셈에 인수를 하나만 전달했을 때 나머지 인수도 같은 타입인 경우가 압도적으로 많다.
이 인스턴스를 기본 인스턴스로 만들려면 {anchorTerm defaultAdd}`default_instance` 속성을 붙인다.

```anchor defaultAdd
@[default_instance]
instance [Add α] : HPlus α α α where
  hPlus := Add.add
```
이 기본 인스턴스가 있으면 위 예에서 더 유용한 타입을 얻는다.
```anchor plusFive
#check HPlus.hPlus (5 : Nat)
```
결과는 다음과 같다.
```anchorInfo plusFive
HPlus.hPlus 5 : Nat → Nat
```

오버로딩할 수 있는 이종 연산과 동종 연산이 모두 있는 연산자는 각각 이 방식을 따른다. 기본 인스턴스 덕분에 이종 연산이 필요한 곳에서 동종 연산을 쓸 수 있다.
중위 연산자 표기는 이종 연산 호출로 바뀌고, 가능하면 동종 연산에 대한 기본 인스턴스가 선택된다.

마찬가지로 {anchorTerm fiveType}`5`만 적어도 {moduleName}`OfNat` 인스턴스를 고를 추가 정보를 기다리는 메타변수가 타입에 남지 않고 {anchorTerm fiveType}`Nat` 값을 얻는다.
{moduleName}`Nat`에 대한 {moduleName}`OfNat` 인스턴스가 기본 인스턴스이기 때문이다.

기본 인스턴스에는 _우선순위_를 줄 수도 있다. 적용할 수 있는 인스턴스가 여럿일 때는 우선순위가 선택에 영향을 준다.
기본 인스턴스의 우선순위를 더 알아보려면 Lean 설명서를 참고하라.


# 연습문제
%%%
tag := "out-params-exercises"
%%%

두 좌표 성분에 각각 스칼라를 곱하는 {anchorTerm MulPPoint}`HMul (PPoint α) α (PPoint α)` 인스턴스를 정의하라.
{anchorTerm MulPPoint}`Mul α` 인스턴스가 있는 모든 타입 {anchorName MulPPoint}`α`에서 동작해야 한다. 예를 들어 다음 식을 평가하면
```anchor HMulPPoint
#eval {x := 2.5, y := 3.7 : PPoint Float} * 2.0
```
다음 결과가 나와야 한다.
```anchorInfo HMulPPoint
{ x := 5.000000, y := 7.400000 }
```
