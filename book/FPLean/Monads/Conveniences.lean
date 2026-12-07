module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads.Conveniences"

#doc (Manual) "그 밖의 편의 기능" =>
%%%
file := "Additional-Conveniences"
tag := "monads-conveniences"
%%%

# 여러 인수의 타입을 한 번에 쓰기
%%%
tag := "shared-argument-types"
%%%

타입이 같은 인수를 여러 개 받는 함수를 정의할 때는 콜론 하나 앞에 인수의 이름을 함께 쓸 수 있다. 예를 들어 다음 정의는

```anchor equalHuhOld
def equal? [BEq α] (x : α) (y : α) : Option α :=
  if x == y then
    some x
  else
    none
```
이렇게 쓸 수 있다.

```anchor equalHuhNew
def equal? [BEq α] (x y : α) : Option α :=
  if x == y then
    some x
  else
    none
```
타입 시그니처가 길 때 특히 유용하다.

# 선행 점 표기법
%%%
tag := "leading-dot-notation"
%%%

귀납적 타입의 생성자는 이름 공간에 속한다. 덕분에 서로 관련 있는 귀납적 타입 여럿이 같은 생성자 이름을 쓸 수 있지만 코드가 길어지기도 한다. 문맥에서 어느 귀납적 타입인지 알 수 있다면 이름 공간을 생략하고 생성자 이름 앞에 점을 붙일 수 있다. Lean은 기대 타입을 보고 생성자 이름을 해석한다. 예를 들어 이진 트리의 좌우를 뒤집는 함수는 다음과 같이 쓸 수 있다.

```anchor mirrorOld
def BinTree.mirror : BinTree α → BinTree α
  | BinTree.leaf => BinTree.leaf
  | BinTree.branch l x r => BinTree.branch (mirror r) x (mirror l)
```
이름 공간을 생략하면 코드가 훨씬 짧아진다. 다만 Lean 컴파일러가 없는 코드 리뷰 도구 같은 곳에서는 프로그램을 읽기 어려워질 수도 있다.

```anchor mirrorNew
def BinTree.mirror : BinTree α → BinTree α
  | .leaf => .leaf
  | .branch l x r => .branch (mirror r) x (mirror l)
```

식의 기대 타입을 보고 이름 공간을 결정하는 방식은 생성자 이외의 이름에도 쓸 수 있다. 예를 들어 {anchorName BinTreeEmpty}`BinTree`를 만드는 또 다른 방법으로 {anchorName BinTreeEmpty}`BinTree.empty`를 정의하면 이 이름도 점 표기법으로 쓸 수 있다.

```anchor BinTreeEmpty
def BinTree.empty : BinTree α := .leaf
```
```anchor emptyDot
#check (.empty : BinTree Nat)
```
```anchorInfo emptyDot
BinTree.empty : BinTree Nat
```

# 선택 패턴
%%%
tag := "or-patterns"
%%%

{kw}`match` 식처럼 여러 패턴을 쓸 수 있는 곳에서는 서로 다른 패턴이 같은 결과 식을 공유할 수 있다. 요일을 나타내는 데이터 타입 {anchorName Weekday}`Weekday`를 살펴보자.

```anchor Weekday
inductive Weekday where
  | monday
  | tuesday
  | wednesday
  | thursday
  | friday
  | saturday
  | sunday
deriving Repr
```

패턴 매칭으로 그날이 주말인지 확인할 수 있다.

```anchor isWeekendA
def Weekday.isWeekend (day : Weekday) : Bool :=
  match day with
  | Weekday.saturday => true
  | Weekday.sunday => true
  | _ => false
```
생성자에 점 표기법을 쓰기만 해도 정의가 간단해진다.

```anchor isWeekendB
def Weekday.isWeekend (day : Weekday) : Bool :=
  match day with
  | .saturday => true
  | .sunday => true
  | _ => false
```
주말에 해당하는 두 패턴의 결과 식이 {anchorName isWeekendC}`true`로 같으므로 둘을 한데 묶을 수 있다.

```anchor isWeekendC
def Weekday.isWeekend (day : Weekday) : Bool :=
  match day with
  | .saturday | .sunday => true
  | _ => false
```
인수에 이름을 붙이지 않으면 더 간단하게 쓸 수 있다.

```anchor isWeekendD
def Weekday.isWeekend : Weekday → Bool
  | .saturday | .sunday => true
  | _ => false
```

내부적으로는 결과 식을 각 패턴에 그대로 복사한다. 따라서 패턴에서 변수를 바인딩해도 된다. 다음 예에서는 양쪽에 같은 타입의 값을 담는 합 타입에서 {anchorName SumNames}`inl`과 {anchorName SumNames}`inr` 생성자를 벗겨 낸다.

```anchor condense
def condense : α ⊕ α → α
  | .inl x | .inr x => x
```
결과 식을 따로 복사하므로 각 패턴이 바인딩하는 변수의 타입이 같을 필요도 없다. 여러 타입에서 동작하는 오버로딩된 함수를 쓰면, 서로 다른 타입의 변수를 바인딩하는 패턴에도 결과 식 하나를 쓸 수 있다.

```anchor stringy
def stringy : Nat ⊕ Weekday → String
  | .inl x | .inr x => s!"It is {repr x}"
```
각 패턴에서 결과 식이 성립해야 하므로 실제로는 모든 패턴이 공통으로 바인딩하는 변수만 결과 식에서 참조할 수 있다. {anchorName getTheNat}`getTheNat`에서는 {anchorName getTheNat}`n`만 쓸 수 있고, {anchorName getTheNat}`x`나 {anchorName getTheNat}`y`를 쓰려고 하면 오류가 난다.

```anchor getTheNat
def getTheNat : (Nat × α) ⊕ (Nat × β) → Nat
  | .inl (n, x) | .inr (n, y) => n
```
비슷한 정의에서 {anchorName getTheAlpha}`x`를 참조하려고 하면 두 번째 패턴에는 {anchorName getTheAlpha}`x`가 없으므로 오류가 난다.
```anchor getTheAlpha
def getTheAlpha : (Nat × α) ⊕ (Nat × α) → α
  | .inl (n, x) | .inr (n, y) => x
```
```anchorError getTheAlpha
Unknown identifier `x`
```

패턴 매칭의 각 분기에 결과 식을 그대로 복사한다는 점 때문에 뜻밖의 동작이 나타날 수도 있다. 예를 들어 다음 정의는 Lean이 받아들인다. {anchorName SumNames}`inr` 분기의 결과 식에서는 {anchorName getTheString}`str`의 전역 정의를 참조하기 때문이다.

```anchor getTheString
def str := "Some string"

def getTheString : (Nat × String) ⊕ (Nat × β) → String
  | .inl (n, str) | .inr (n, y) => str
```
두 생성자에 각각 이 함수를 호출해 보면 헷갈리기 쉬운 동작이 드러난다. 첫 번째 경우에는 Lean이 {anchorName getTheString}`β`를 어느 타입으로 정할지 알 수 있도록 타입을 명시해야 한다.
```anchor getOne
#eval getTheString (.inl (20, "twenty") : (Nat × String) ⊕ (Nat × String))
```
```anchorInfo getOne
"twenty"
```
두 번째 경우에는 전역 정의를 쓴다.
```anchor getTwo
#eval getTheString (.inr (20, "twenty"))
```
```anchorInfo getTwo
"Some string"
```

{anchorName isWeekendD}`Weekday.isWeekend`에서처럼 선택 패턴을 쓰면 정의가 훨씬 간결하고 분명해지기도 한다. 다만 예상 밖으로 동작할 수 있으므로, 특히 타입이 서로 다른 변수가 등장하거나 패턴들이 서로 겹치지 않는 변수들을 바인딩할 때는 주의해서 쓰는 편이 좋다.
