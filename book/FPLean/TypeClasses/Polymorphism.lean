module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true



#doc (Manual) "타입 클래스와 다형성" =>
%%%
file := "Type-Classes-and-Polymorphism"
tag := "tc-polymorphism"
%%%

어떤 함수가 _어떻게_ 오버로딩되어 있든 사용할 수 있는 함수를 작성하면 유용할 때가 있다.
예를 들어 {anchorTerm printlnType}`IO.println`은 {anchorTerm printlnType}`ToString` 인스턴스가 있는 타입이라면 무엇이든 처리한다.
필요한 인스턴스는 대괄호로 감싸서 표시한다. {anchorTerm printlnType}`IO.println`의 타입은 {anchorTerm printlnType}`{α : Type} → [ToString α] → α → IO Unit`이다.
이 타입을 읽어 보자. {anchorTerm printlnType}`IO.println`은 {anchorTerm printlnType}`α` 타입의 인수를 하나 받고, 이 타입은 Lean이 자동으로 알아내야 한다. 또 {anchorTerm printlnType}`α`에 쓸 수 있는 {anchorTerm printlnType}`ToString` 인스턴스가 있어야 한다.
반환값은 {anchorTerm printlnType}`IO` 작업이다.


# 다형적 함수의 타입 확인하기
%%%
tag := "checking-polymorphic-types"
%%%

암시적 인수를 받거나 타입 클래스를 쓰는 함수의 타입을 확인하려면 구문 하나를 더 알아야 한다.
그냥 다음과 같이 입력하면
```anchor printlnMetas
#check (IO.println)
```
메타변수가 들어 있는 타입이 나온다.
```anchorInfo printlnMetas
IO.println : ?m.2620 → IO Unit
```
Lean은 암시적 인수를 알아낼 수 있는 만큼 추론한다. 메타변수가 남았다는 것은 아직 인수를 정할 만한 타입 정보를 충분히 얻지 못했다는 뜻이다.
함수의 시그니처를 확인하려면 이름 앞에 골뱅이({anchorTerm printlnNoMetas}`@`)를 써서 이런 암시적 처리를 막을 수 있다.
```anchor printlnNoMetas
#check @IO.println
```
```anchorInfo printlnNoMetas
@IO.println : {α : Type u_1} → [ToString α] → α → IO Unit
```
{lit}`Type` 뒤에 붙은 {lit}`u_1`은 아직 소개하지 않은 기능과 관련이 있다.
지금은 {lit}`Type`에 붙는 이 매개변수를 눈여겨보지 않아도 된다.

# 인스턴스 암시적 매개변수로 다형적 함수 정의하기
%%%
tag := "defining-polymorphic-functions-with-instance-implicits"
%%%

:::paragraph
리스트의 원소를 모두 더하는 함수에는 인스턴스 두 개가 필요하다. {moduleName}`Add`가 있어야 원소들을 더할 수 있고, {anchorTerm ListSum}`0`에 대한 {moduleName}`OfNat` 인스턴스가 있어야 빈 리스트에서 알맞은 값을 반환할 수 있다.

```anchor ListSum
def List.sumOfContents [Add α] [OfNat α 0] : List α → α
  | [] => 0
  | x :: xs => x + xs.sumOfContents
```
{anchorTerm ListSum}`OfNat α 0` 대신 {anchorTerm ListSumZ}`Zero α`를 요구하도록 정의해도 된다. 두 조건은 동등하지만 {anchorTerm ListSumZ}`Zero α`가 더 읽기 쉬울 수 있다.

```anchor ListSumZ
def List.sumOfContents [Add α] [Zero α] : List α → α
  | [] => 0
  | x :: xs => x + xs.sumOfContents
```
:::

:::paragraph

이 함수는 {anchorTerm fourNats}`Nat` 값의 리스트에는 사용할 수 있지만

```anchor fourNats
def fourNats : List Nat := [1, 2, 3, 4]
```
```anchor fourNatsSum
#eval fourNats.sumOfContents
```
```anchorInfo fourNatsSum
10
```
{anchorTerm fourPos}`Pos` 값의 리스트에는 사용할 수 없다.

```anchor fourPos
def fourPos : List Pos := [1, 2, 3, 4]
```
```anchor fourPosSum
#eval fourPos.sumOfContents
```
```anchorError fourPosSum
failed to synthesize instance of type class
  Zero Pos

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
Lean 표준 라이브러리에는 이 함수가 {moduleName}`List.sum`이라는 이름으로 들어 있다.

:::

필요한 인스턴스를 대괄호 안에 적은 것을 *인스턴스 암시적 매개변수*(instance implicit)라고 한다.
내부적으로 각 타입 클래스는 오버로딩할 연산마다 필드를 하나씩 가진 구조체를 정의한다.
인스턴스는 그 구조체 타입의 값이고, 각 필드에는 해당 연산의 구현이 들어 있다.
함수를 호출하는 곳에서 Lean은 각 인스턴스 암시적 매개변수에 전달할 인스턴스 값을 찾아야 한다.
일반적인 암시적 매개변수와 인스턴스 암시적 매개변수의 가장 중요한 차이는 Lean이 인수 값을 찾는 방식이다.
일반적인 암시적 인수에는 *단일화*(unification)라는 기법을 사용한다. 프로그램이 타입 검사를 통과하게 해 줄 하나의 고유한 인수 값을 찾는 것이다.
이 과정에는 함수 정의와 호출 지점에 나타난 구체적인 타입만 쓰인다.
반면 인스턴스 암시적 인수를 찾을 때는 Lean에 내장된 인스턴스 값의 표를 조회한다.

{anchorName OfNatPos}`Pos`에 대한 {anchorTerm OfNatPos}`OfNat` 인스턴스가 자연수 {anchorName OfNatPos}`n`을 자동 암시적 인수로 받았듯이, 인스턴스 자체도 인스턴스 암시적 인수를 받을 수 있다.
앞서 {ref "polymorphism"}[다형성 절]에서 좌표 타입이 다형적인 점을 소개했다.

```anchor PPoint
structure PPoint (α : Type) where
  x : α
  y : α
```
두 점을 더하려면 {anchorName PPoint}`x` 필드끼리, {anchorName PPoint}`y` 필드끼리 더해야 한다.
따라서 {anchorName AddPPoint}`PPoint`의 {anchorName AddPPoint}`Add` 인스턴스를 만들려면 필드의 타입이 무엇이든 그 타입에 대한 {anchorName AddPPoint}`Add` 인스턴스가 필요하다.
다시 말해 {anchorName AddPPoint}`PPoint`의 {anchorName AddPPoint}`Add` 인스턴스는 {anchorName AddPPoint}`α`에 대한 또 다른 {anchorName AddPPoint}`Add` 인스턴스를 요구한다.

```anchor AddPPoint
instance [Add α] : Add (PPoint α) where
  add p1 p2 := { x := p1.x + p2.x, y := p1.y + p2.y }
```
Lean은 두 점을 더하는 식을 만나면 인스턴스를 탐색해 이 인스턴스를 찾는다.
그다음에는 {anchorTerm AddPPoint}`Add α` 인스턴스를 다시 탐색한다.

이렇게 구성한 인스턴스 값은 타입 클래스에 해당하는 구조체 타입의 값이다.
재귀적인 *인스턴스 탐색*(instance search)에 성공하면 다른 구조체 값을 참조하는 구조체 값을 얻는다.
{anchorTerm AddPPointNat}`Add (PPoint Nat)` 인스턴스에는 탐색으로 찾은 {anchorTerm AddPPointNat}`Add Nat` 인스턴스에 대한 참조가 들어 있다.

이 재귀적 탐색 덕분에 타입 클래스로는 단순한 함수 오버로딩보다 훨씬 많은 일을 할 수 있다.
다형적 인스턴스를 모아 둔 라이브러리가 있으면, 컴파일러는 원하는 타입만 보고 필요한 코드 조각을 스스로 조립한다.
인스턴스 인수를 받는 다형적 함수를 작성한다는 것은, 필요할 때 타입 클래스 기능으로 내부에서 보조 함수들을 조립해 달라고 요청하는 셈이다.
따라서 API 사용자는 필요한 구성 요소를 일일이 연결하지 않아도 된다.


# 메서드와 암시적 인수
%%%
tag := "method-implicit-params"
%%%

{anchorTerm ofNatType}`OfNat.ofNat`의 타입을 보면 뜻밖일 수 있다.
그 타입은 {anchorTerm ofNatType}`: {α : Type} → (n : Nat) → [OfNat α n] → α`인데, {anchorTerm ofNatType}`Nat` 타입의 인수 {anchorTerm ofNatType}`n`이 함수의 명시적 매개변수로 들어 있다.
그런데 메서드 선언에서 {anchorName OfNat}`ofNat`의 타입은 그저 {anchorName ofNatType}`α`다.
이렇게 달라 보이는 이유는 타입 클래스를 선언했을 때 실제로 다음 세 가지가 생기기 때문이다.

 * 오버로딩할 각 연산의 구현을 담는 구조체 타입
 * 클래스와 이름이 같은 이름 공간
 * 각 메서드에 대해 인스턴스에서 그 구현을 꺼내 오는 함수. 이 함수는 클래스의 이름 공간에 속한다.

새 구조체를 선언하면 접근 함수들도 함께 선언되는 것과 비슷하다.
주된 차이는 구조체의 접근 함수는 구조체 값을 명시적 매개변수로 받지만, 타입 클래스의 메서드는 인스턴스 값을 Lean이 자동으로 찾는 인스턴스 암시적 매개변수로 받는다는 점이다.

Lean이 인스턴스를 찾으려면 인스턴스의 매개변수를 알아야 한다.
따라서 타입 클래스의 각 매개변수는 메서드에서도 매개변수로 나타나야 하며, 인스턴스보다 앞에 와야 한다.
Lean이 값을 알아낼 수 있다면 이런 매개변수를 암시적으로 두는 것이 가장 편리하다.
예를 들어 {anchorTerm addType}`Add.add`의 타입은 {anchorTerm addType}`{α : Type} → [Add α] → α → α → α`이다.
여기서 타입 매개변수 {anchorTerm addType}`α`는 암시적으로 둘 수 있다. {anchorTerm addType}`Add.add`의 인수를 보면 사용자가 어느 타입을 의도했는지 알 수 있기 때문이다.
이렇게 알아낸 타입으로 {anchorTerm addType}`Add` 인스턴스를 찾는다.

하지만 {anchorName ofNatType}`OfNat.ofNat`가 해석할 {moduleName}`Nat` 리터럴은 다른 어떤 매개변수의 타입에도 들어 있지 않다.
따라서 {anchorName ofNatType}`n`을 암시적 매개변수로 두면 Lean이 값을 알아낼 단서가 없어 API를 사용하기 몹시 불편해진다.
이럴 때 Lean은 클래스 메서드의 해당 매개변수를 명시적으로 둔다.



# 연습문제
%%%
tag := "type-class-polymorphism-exercises"
%%%

## 짝수 리터럴
%%%
tag := "Functional-Programming-in-Lean--Overloading-and-Type-Classes--Type-Classes-and-Polymorphism--Exercises--Even-Number-Literals"
%%%


{ref "even-numbers-ex"}[앞 절의 연습문제]에서 정의한 짝수 데이터 타입에 대해 재귀적인 인스턴스 탐색을 사용하는 {anchorName ofNatType}`OfNat` 인스턴스를 작성하라.

## 재귀적인 인스턴스 탐색의 깊이
%%%
tag := "Functional-Programming-in-Lean--Overloading-and-Type-Classes--Type-Classes-and-Polymorphism--Exercises--Recursive-Instance-Search-Depth"
%%%

Lean 컴파일러가 인스턴스를 재귀적으로 탐색하는 횟수에는 한계가 있다.
따라서 앞 문제에서 정의한 짝수 리터럴의 크기에도 한계가 있다. 실험을 통해 그 한계를 찾아라.
