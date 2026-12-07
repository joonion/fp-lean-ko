module
public import VersoManual
import FPLean.Examples

import FPLean.Monads.Class
import FPLean.Monads.Arithmetic
import FPLean.Monads.Do
import FPLean.Monads.IO
import FPLean.Monads.Conveniences
import FPLean.Monads.Summary


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads"

#doc (Manual) "모나드" =>
%%%
tag := "monads"
file := "Monads"
%%%

C#과 Kotlin에서는 {CSharp}`?.` 연산자로 null일 수도 있는 값의 속성을 조회하거나 메서드를 호출한다. 호출 대상이 {CSharp}`null`이면 식 전체의 값도 null이다. 그렇지 않으면 {CSharp}`null`이 아닌 실제 값에 대해 호출이 이루어진다. {CSharp}`?.`를 여러 번 이어 쓰면 처음으로 {Kotlin}`null`이 나오는 순간 조회가 끝난다. 이렇게 null 검사를 연결하면 {kw}`if`를 여러 겹 중첩할 때보다 코드를 작성하고 유지하기가 훨씬 쉽다.

오류 코드도 일일이 검사해서 다음 단계로 전달하는 것보다 예외를 쓰는 편이 훨씬 편리하다. 로그를 남길 때도 함수마다 로그와 반환값을 한꺼번에 돌려주기보다는 전용 로깅 프레임워크를 쓰는 편이 쉽다. 대개 null 검사를 연결하거나 예외를 쓰려면 언어 설계자가 미리 그런 쓰임새를 고려해야 한다. 한편 로깅 프레임워크는 보통 부수 효과를 이용해 로그를 남기는 코드와 로그를 모으는 코드를 분리한다.

# 하나의 API를 여러 곳에 쓰기
%%%
file := "One-API___-Many-Applications"
tag := "monad-api-examples"
%%%

이 모든 기능과 그 밖의 여러 기능을 라이브러리 코드로 구현할 수 있다. 모두 {moduleName}`Monad`라는 공통 API의 인스턴스다. Lean에는 이 API를 편리하게 쓰는 전용 구문이 있지만, 구문만 보면 그 안에서 무슨 일이 일어나는지 이해하기 어려울 수 있다. 이 장에서는 먼저 null 검사를 직접 중첩하는 과정부터 자세히 살펴보고, 거기서 출발해 여러 곳에 두루 쓸 수 있는 편리한 API를 만들어 간다. 처음에는 번거로워 보여도 조금만 기다려 보자.

## {lit}`none` 검사에서 반복 줄이기
%%%
tag := "example-option-monad"
%%%

:::paragraph
Lean에서는 패턴 매칭으로 값이 없는 경우를 잇달아 검사할 수 있다. 리스트의 첫 번째 원소 하나만 구하려면 선택적 인덱스 표기로 충분하다.

```anchor first
def first (xs : List α) : Option α :=
  xs[0]?
```
:::

:::paragraph
빈 리스트에는 첫 번째 원소가 없으므로 결과 타입은 {anchorName first}`Option`이어야 한다. 첫 번째와 세 번째 원소를 꺼내려면 각각의 조회 결과가 {moduleName}`none`이 아닌지 검사해야 한다.

```anchor firstThird
def firstThird (xs : List α) : Option (α × α) :=
  match xs[0]? with
  | none => none
  | some first =>
    match xs[2]? with
    | none => none
    | some third =>
      some (first, third)
```
첫 번째, 세 번째, 다섯 번째 원소까지 꺼내려면 값이 {moduleName}`none`이 아닌지 더 많이 검사해야 한다.

```anchor firstThirdFifth
def firstThirdFifth (xs : List α) : Option (α × α × α) :=
  match xs[0]? with
  | none => none
  | some first =>
    match xs[2]? with
    | none => none
    | some third =>
      match xs[4]? with
      | none => none
      | some fifth =>
        some (first, third, fifth)
```
여기에 일곱 번째 원소까지 더하면 벌써 코드를 관리하기가 벅차다.

```anchor firstThirdFifthSeventh
def firstThirdFifthSeventh (xs : List α) : Option (α × α × α × α) :=
  match xs[0]? with
  | none => none
  | some first =>
    match xs[2]? with
    | none => none
    | some third =>
      match xs[4]? with
      | none => none
      | some fifth =>
        match xs[6]? with
        | none => none
        | some seventh =>
          some (first, third, fifth, seventh)
```
:::

:::paragraph
근본적인 문제는 이 코드가 두 가지 일을 한꺼번에 한다는 점이다. 원하는 번호의 원소를 꺼내면서 그 원소가 모두 있는지도 확인한다. 두 번째 일을 하느라 {moduleName}`none`인 경우를 처리하는 코드를 여기저기 복사해 붙였다. 이처럼 반복되는 부분은 보조 함수로 빼내면 좋다.

```anchor andThenOption
def andThen (opt : Option α) (next : α → Option β) : Option β :=
  match opt with
  | none => none
  | some x => next x
```
이 보조 함수는 C#이나 Kotlin의 {CSharp}`?.`처럼 쓰이며 {moduleName}`none`를 다음 단계로 전달하는 일을 맡는다. 인수는 두 개다. 첫째는 값이 없을 수도 있고, 둘째는 그 값이 {moduleName}`none`가 아닐 때 적용할 함수다. 첫 번째 인수가 {moduleName}`none`이면 보조 함수도 {moduleName}`none`를 반환한다. 첫 번째 인수가 {moduleName}`none`가 아니면 {moduleName}`some` 생성자 안의 값에 함수를 적용한다.
:::

:::paragraph
이제 {anchorName firstThirdandThen}`firstThird`를 다시 작성해 패턴 매칭을 하던 자리에 {anchorName firstThirdandThen}`andThen`을 쓸 수 있다.

```anchor firstThirdandThen
def firstThird (xs : List α) : Option (α × α) :=
  andThen xs[0]? fun first =>
  andThen xs[2]? fun third =>
  some (first, third)
```
Lean에서는 함수를 인수로 전달할 때 괄호로 감쌀 필요가 없다. 다음은 같은 정의에 괄호를 더 쓰고 함수 본문을 들여쓴 것이다.

```anchor firstThirdandThenExpl
def firstThird (xs : List α) : Option (α × α) :=
  andThen xs[0]? (fun first =>
    andThen xs[2]? (fun third =>
      some (first, third)))
```
보조 함수 {anchorName firstThirdandThenExpl}`andThen`은 값이 차례로 흘러가는 일종의 ‘파이프라인’을 만든다. 앞에서 조금 낯설게 들여쓴 버전에서는 이런 흐름이 더 잘 보인다. {anchorName firstThirdandThenExpl}`andThen`을 쓰는 구문을 다듬으면 계산 과정을 한층 쉽게 읽을 수 있다.
:::

### 중위 연산자
%%%
tag := "defining-infix-operators"
%%%


Lean에서 {kw}`infix`, {kw}`infixl`, {kw}`infixr` 명령은 각각 결합하지 않는 중위 연산자, 왼쪽으로 결합하는 중위 연산자, 오른쪽으로 결합하는 중위 연산자를 선언한다. {termAnchor "--tech-term-left-associative"}[]{deftech (key := "left associative")}[*왼쪽 결합*](left associative) 연산자를 연달아 쓰고 괄호로 묶어 보면 여는 괄호가 식 왼쪽에 모인다. 덧셈 연산자 {lit}`+`는 왼쪽으로 결합하므로 {anchorTerm plusFixity}`w + x + y + z`는 {anchorTerm plusFixity}`(((w + x) + y) + z)`와 같다. 거듭제곱 연산자 {lit}`^`는 오른쪽으로 결합하므로 {anchorTerm powFixity}`w ^ x ^ y ^ z`는 {anchorTerm powFixity}`w ^ (x ^ (y ^ z))`와 같다. {lit}`<` 같은 비교 연산자는 어느 쪽으로도 결합하지 않는다. 그래서 {lit}`x < y < z`는 구문 오류이며, 묶으려는 부분에 직접 괄호를 써야 한다.

:::paragraph
다음과 같이 선언하면 {anchorName andThenOptArr}`andThen`을 중위 연산자로 쓸 수 있다.

```anchor andThenOptArr
infixl:55 " ~~> " => andThen
```
콜론 다음에 오는 수는 새 중위 연산자의 {termAnchor "--tech-term-precedence"}[]{deftech (key := "precedence")}[*우선순위*](precedence)를 정한다. 보통 수학 표기에서는 {lit}`+`와 {lit}`*`가 모두 왼쪽으로 결합하지만 {anchorTerm plusTimesPrec}`x + y * z`는 {anchorTerm plusTimesPrec}`x + (y * z)`와 같다. Lean에서 {lit}`+`의 우선순위는 65이고 {lit}`*`의 우선순위는 70이다. 우선순위가 높은 연산자를 먼저 적용한다. 앞에서 선언한 {lit}`~~>`보다 {lit}`+`와 {lit}`*`의 우선순위가 높으므로 둘 다 먼저 적용한다. 여러 연산자에 쓰기 편한 우선순위를 정하려면 대개 다양한 예제로 실험해 보아야 한다.
:::

새 중위 연산자 뒤에는 이중 화살표 {lit}`=>`와 그 연산자로 호출할 함수의 이름을 쓴다. Lean 표준 라이브러리는 이 기능으로 중위 연산자 {lit}`+`와 {lit}`*`가 각각 {moduleName}`HAdd.hAdd`와 {moduleName}`HMul.hMul`를 가리키게 한다. 덕분에 타입 클래스로 중위 연산자를 오버로딩할 수 있다. 여기서 쓰는 {anchorName firstThirdandThen}`andThen`은 일반 함수다.

:::paragraph
{anchorName andThenOptArr}`andThen`을 중위 연산자로 정의했으니 {anchorName firstThirdInfix (show := firstThird)}`firstThirdInfix`를 다시 써 보자. 이제 {moduleName}`none` 검사가 파이프라인을 따라 이어지는 모습이 한눈에 보인다.

```anchor firstThirdInfix
def firstThirdInfix (xs : List α) : Option (α × α) :=
  xs[0]? ~~> fun first =>
  xs[2]? ~~> fun third =>
  some (first, third)
```
함수가 커질수록 이 표기가 훨씬 간결하다.
```anchor firstThirdFifthSeventInfix
def firstThirdFifthSeventh (xs : List α) : Option (α × α × α × α) :=
  xs[0]? ~~> fun first =>
  xs[2]? ~~> fun third =>
  xs[4]? ~~> fun fifth =>
  xs[6]? ~~> fun seventh =>
  some (first, third, fifth, seventh)
```
:::

## 오류 메시지 전달하기
%%%
tag := "example-except-monad"
%%%

Lean 같은 순수 함수형 언어에는 오류를 처리하기 위한 예외 체계가 내장되어 있지 않다. 예외를 던지거나 잡는 동작은 식을 한 단계씩 평가하는 모형에서 벗어나기 때문이다. 물론 함수형 프로그램에서도 오류를 처리해야 한다. 예를 들어 {anchorName firstThirdFifthSeventInfix}`firstThirdFifthSeventh`를 쓰는 사람이라면 리스트의 길이가 얼마였고 어느 위치의 원소를 찾지 못했는지 알고 싶을 것이다.

:::paragraph
보통은 오류나 결과 중 하나를 나타내는 데이터 타입을 정의한다. 그런 다음 예외를 던지던 함수를 이 타입의 값을 반환하는 함수로 바꾼다.

```anchor Except
inductive Except (ε : Type) (α : Type) where
  | error : ε → Except ε α
  | ok : α → Except ε α
deriving BEq, Hashable, Repr
```
타입 변수 {anchorName Except}`ε`은 함수에서 발생할 수 있는 오류의 타입을 나타낸다. 호출하는 쪽에서는 오류와 성공을 모두 처리해야 한다. 그런 점에서 타입 변수 {anchorName Except}`ε`은 Java의 검사 예외 목록과 역할이 조금 비슷하다.
:::

:::paragraph
{anchorName first}`Option`과 마찬가지로 {anchorName Except}`Except`로도 리스트에서 원소를 찾지 못했음을 나타낼 수 있다. 여기서는 오류 타입으로 {moduleName}`String`을 쓴다.

```anchor getExcept
def get (xs : List α) (i : Nat) : Except String α :=
  match xs[i]? with
  | none => Except.error s!"Index {i} not found (maximum is {xs.length - 1})"
  | some x => Except.ok x
```
범위 안의 인덱스로 조회하면 {anchorName ExceptExtra}`Except.ok`가 나온다.
```anchor ediblePlants
def ediblePlants : List String :=
  ["ramsons", "sea plantain", "sea buckthorn", "garden nasturtium"]
```
```anchor success
#eval get ediblePlants 2
```
```anchorInfo success
Except.ok "sea buckthorn"
```
범위를 벗어난 인덱스로 조회하면 {anchorName ExceptExtra}`Except.error`가 나온다.
```anchor failure
#eval get ediblePlants 4
```
```anchorInfo failure
Except.error "Index 4 not found (maximum is 3)"
```
:::

:::paragraph
리스트에서 원소를 한 번만 조회할 때는 값이나 오류를 손쉽게 반환할 수 있다.
```anchor firstExcept
def first (xs : List α) : Except String α :=
  get xs 0
```
두 번 조회하려면 각 조회가 실패할 가능성을 처리해야 한다.
```anchor firstThirdExcept
def firstThird (xs : List α) : Except String (α × α) :=
  match get xs 0 with
  | Except.error msg => Except.error msg
  | Except.ok first =>
    match get xs 2 with
    | Except.error msg => Except.error msg
    | Except.ok third =>
      Except.ok (first, third)
```
조회가 한 번 더 늘어나면 오류 처리 코드도 더 늘어난다.
```anchor firstThirdFifthExcept
def firstThirdFifth (xs : List α) : Except String (α × α × α) :=
  match get xs 0 with
  | Except.error msg => Except.error msg
  | Except.ok first =>
    match get xs 2 with
    | Except.error msg => Except.error msg
    | Except.ok third =>
      match get xs 4 with
      | Except.error msg => Except.error msg
      | Except.ok fifth =>
        Except.ok (first, third, fifth)
```
여기에 조회를 한 번 더 추가하면 벌써 코드를 관리하기가 벅차다.
```anchor firstThirdFifthSeventhExcept
def firstThirdFifthSeventh (xs : List α) : Except String (α × α × α × α) :=
  match get xs 0 with
  | Except.error msg => Except.error msg
  | Except.ok first =>
    match get xs 2 with
    | Except.error msg => Except.error msg
    | Except.ok third =>
      match get xs 4 with
      | Except.error msg => Except.error msg
      | Except.ok fifth =>
        match get xs 6 with
        | Except.error msg => Except.error msg
        | Except.ok seventh =>
          Except.ok (first, third, fifth, seventh)
```
:::

:::paragraph
이번에도 반복되는 부분을 보조 함수로 빼낼 수 있다. 함수는 매 단계에서 오류가 있는지 검사하고 성공했을 때만 다음 계산으로 넘어간다. {anchorName andThenExcept}`Except`에 맞게 {anchorName andThenExcept}`andThen`을 새로 정의해 보자.

```anchor andThenExcept
def andThen (attempt : Except e α) (next : α → Except e β) : Except e β :=
  match attempt with
  | Except.error msg => Except.error msg
  | Except.ok x => next x
```
{anchorName first}`Option`에서처럼 이 버전의 {anchorName andThenExcept}`andThen`을 쓰면 {anchorName firstThirdAndThenExcept}`firstThird'`를 더 간결하게 정의할 수 있다.

```anchor firstThirdAndThenExcept
def firstThird' (xs : List α) : Except String (α × α) :=
  andThen (get xs 0) fun first  =>
  andThen (get xs 2) fun third =>
  Except.ok (first, third)
```
:::

:::paragraph
{anchorName first}`Option`과 {anchorName andThenExcept}`Except`에는 공통으로 두 가지 패턴이 반복된다. 하나는 매 단계에서 중간 결과를 검사하는 일로, 이미 {anchorName andThenExcept}`andThen`으로 빼냈다. 다른 하나는 마지막에 성공한 결과를 돌려주는 일로, 각각 {moduleName}`some`과 {anchorName andThenExcept}`Except.ok`를 쓴다. 편의상 성공도 {anchorName okExcept}`ok`라는 보조 함수로 빼내자.

```anchor okExcept
def ok (x : α) : Except ε α := Except.ok x
```
마찬가지로 실패도 {anchorName failExcept}`fail`이라는 보조 함수로 빼낼 수 있다.

```anchor failExcept
def fail (err : ε) : Except ε α := Except.error err
```
{anchorName okExcept}`ok`와 {anchorName failExcept}`fail`을 쓰면 {anchorName getExceptEffects}`get`을 조금 더 읽기 쉽다.

```anchor getExceptEffects
def get (xs : List α) (i : Nat) : Except String α :=
  match xs[i]? with
  | none => fail s!"Index {i} not found (maximum is {xs.length - 1})"
  | some x => ok x
```
:::

:::paragraph
{anchorName andThenExceptInfix}`andThen`의 중위 연산자를 선언하면 {anchorName firstThirdInfixExcept}`firstThird`도 {anchorName first}`Option`을 반환하는 버전만큼 간결해진다.

```anchor andThenExceptInfix
infixl:55 " ~~> " => andThen
```

```anchor firstThirdInfixExcept
def firstThird (xs : List α) : Except String (α × α) :=
  get xs 0 ~~> fun first =>
  get xs 2 ~~> fun third =>
  ok (first, third)
```
더 큰 함수에도 같은 방식을 적용할 수 있다.

```anchor firstThirdFifthSeventInfixExcept
def firstThirdFifthSeventh (xs : List α) : Except String (α × α × α × α) :=
  get xs 0 ~~> fun first =>
  get xs 2 ~~> fun third =>
  get xs 4 ~~> fun fifth =>
  get xs 6 ~~> fun seventh =>
  ok (first, third, fifth, seventh)
```

:::

## 로그 기록
%%%
tag := "logging"
%%%

:::paragraph
어떤 수를 2로 나눴을 때 나머지가 0이면 짝수다.
```anchor isEven
def isEven (i : Int) : Bool :=
  i % 2 == 0
```
함수 {anchorName sumAndFindEvensDirect}`sumAndFindEvens`는 리스트 원소의 합을 구하면서 도중에 만난 짝수도 기억해 둔다.
```anchor sumAndFindEvensDirect
def sumAndFindEvens : List Int → List Int × Int
  | [] => ([], 0)
  | i :: is =>
    let (moreEven, sum) := sumAndFindEvens is
    (if isEven i then i :: moreEven else moreEven, sum + i)
```
:::

:::paragraph
이 함수는 흔히 쓰이는 패턴을 단순화한 예다. 자료구조를 한 번만 순회하면서 주된 결과를 계산하는 김에 부가적인 결과까지 모아야 할 때가 많다. 로그를 남기는 일이 한 예다. {moduleName}`IO` 작업은 언제든 디스크의 파일에 로그를 남길 수 있다. 하지만 디스크는 Lean 함수가 다루는 수학적 세계 밖에 있으므로 {moduleName}`IO`로 남긴 로그의 성질을 증명하기는 훨씬 어렵다. 또 다른 예로, 다음 함수는 트리를 중위 순회하면서 모든 노드의 값의 합을 구하는 동시에 방문한 노드도 차례로 기록한다.

```anchor inorderSum
def inorderSum : BinTree Int → List Int × Int
  | BinTree.leaf => ([], 0)
  | BinTree.branch l x r =>
    let (leftVisited, leftSum) := inorderSum l
    let (hereVisited, hereSum) := ([x], x)
    let (rightVisited, rightSum) := inorderSum r
    (leftVisited ++ hereVisited ++ rightVisited,
     leftSum + hereSum + rightSum)
```
:::

{anchorName sumAndFindEvensDirect}`sumAndFindEvens`와 {anchorName inorderSum}`inorderSum`에는 같은 구조가 반복된다. 계산의 각 단계는 저장해 둔 데이터의 리스트와 주된 결과를 쌍으로 반환한다. 이어서 리스트를 이어 붙이고, 주된 결과를 계산해 이어 붙인 리스트와 쌍으로 묶는다. 짝수를 저장하는 부분과 합을 구하는 부분이 더 뚜렷이 나뉘도록 {anchorName sumAndFindEvensDirectish}`sumAndFindEvens`를 조금만 고쳐 쓰면 공통 구조가 잘 보인다.

```anchor sumAndFindEvensDirectish
def sumAndFindEvens : List Int → List Int × Int
  | [] => ([], 0)
  | i :: is =>
    let (moreEven, sum) := sumAndFindEvens is
    let (evenHere, ()) := (if isEven i then [i] else [], ())
    (evenHere ++ moreEven, sum + i)
```

누적한 결과와 값을 묶은 쌍에 따로 이름을 붙이면 뜻이 더 분명해진다.

```anchor WithLog
structure WithLog (logged : Type) (α : Type) where
  log : List logged
  val : α
```
계산 결과를 리스트에 모아 두고 값을 다음 단계로 넘기는 일도 보조 함수로 빼낼 수 있다. 이번에도 이름은 {anchorName andThenWithLog}`andThen`이다.

```anchor andThenWithLog
def andThen (result : WithLog α β) (next : β → WithLog α γ) : WithLog α γ :=
  let {log := thisOut, val := thisRes} := result
  let {log := nextOut, val := nextRes} := next thisRes
  {log := thisOut ++ nextOut, val := nextRes}
```
오류를 다룰 때 {anchorName okWithLog}`ok`는 언제나 성공하는 연산이었다. 여기서는 로그에 아무것도 남기지 않고 값만 반환하는 연산이다.

```anchor okWithLog
def ok (x : β) : WithLog α β := {log := [], val := x}
```
{anchorName Except}`Except`에 {anchorName failExcept}`fail`이라는 연산이 있듯이 {anchorName WithLog}`WithLog`에도 로그에 항목을 추가하는 연산이 있어야 한다. 이 연산에서는 따로 돌려줄 값이 없으므로 {anchorName save}`Unit`을 반환한다.

```anchor save
def save (data : α) : WithLog α Unit :=
  {log := [data], val := ()}
```

{anchorName WithLog}`WithLog`, {anchorName andThenWithLog}`andThen`, {anchorName okWithLog}`ok`, {anchorName save}`save`를 쓰면 두 프로그램에서 로그를 남기는 일과 합을 구하는 일을 분리할 수 있다.

```anchor sumAndFindEvensAndThen
def sumAndFindEvens : List Int → WithLog Int Int
  | [] => ok 0
  | i :: is =>
    andThen (if isEven i then save i else ok ()) fun () =>
    andThen (sumAndFindEvens is) fun sum =>
    ok (i + sum)
```

```anchor inorderSumAndThen
def inorderSum : BinTree Int → WithLog Int Int
  | BinTree.leaf => ok 0
  | BinTree.branch l x r =>
    andThen (inorderSum l) fun leftSum =>
    andThen (save x) fun () =>
    andThen (inorderSum r) fun rightSum =>
    ok (leftSum + x + rightSum)
```
이번에도 중위 연산자를 쓰면 계산에서 눈여겨볼 단계가 잘 보인다.

```anchor infixAndThenLog
infixl:55 " ~~> " => andThen
```

```anchor withInfixLogging
def sumAndFindEvens : List Int → WithLog Int Int
  | [] => ok 0
  | i :: is =>
    (if isEven i then save i else ok ()) ~~> fun () =>
    sumAndFindEvens is ~~> fun sum =>
    ok (i + sum)

def inorderSum : BinTree Int → WithLog Int Int
  | BinTree.leaf => ok 0
  | BinTree.branch l x r =>
    inorderSum l ~~> fun leftSum =>
    save x ~~> fun () =>
    inorderSum r ~~> fun rightSum =>
    ok (leftSum + x + rightSum)
```

## 트리의 노드에 번호 매기기
%%%
tag := "numbering-tree-nodes"
%%%

트리의 {termAnchor "--tech-term-inorder-numbering"}[]{deftech (key := "inorder numbering")}[*중위 순회 번호 매기기*](inorder numbering)는 각 데이터에 중위 순회에서 몇 번째로 방문하는지를 나타내는 번호를 붙인다. 예를 들어 다음 {anchorName aTree}`aTree`를 살펴보자.

```anchor aTree
open BinTree in
def aTree :=
  branch
    (branch
       (branch leaf "a" (branch leaf "b" leaf))
       "c"
       leaf)
    "d"
    (branch leaf "e" leaf)
```
중위 순회 순서로 번호를 매기면 다음과 같다.
```anchorInfo numberATree
BinTree.branch
  (BinTree.branch
    (BinTree.branch (BinTree.leaf) (0, "a") (BinTree.branch (BinTree.leaf) (1, "b") (BinTree.leaf)))
    (2, "c")
    (BinTree.leaf))
  (3, "d")
  (BinTree.branch (BinTree.leaf) (4, "e") (BinTree.leaf))
```

:::paragraph
트리는 재귀 함수로 처리하는 것이 가장 자연스럽지만, 트리에 흔히 쓰는 재귀 방식으로는 중위 순회 번호를 매기기가 까다롭다. 왼쪽 하위 트리에서 마지막으로 매긴 번호를 알아야 현재 노드의 데이터에 붙일 번호를 정할 수 있고, 그 번호를 알아야 오른쪽 하위 트리의 시작 번호도 정할 수 있기 때문이다. 명령형 언어에서는 다음에 매길 번호를 가변 변수에 저장하면 이 문제를 해결할 수 있다. 다음 Python 프로그램은 가변 변수로 중위 순회 번호를 매긴다.
```includePython "../examples/inorder_python/inordernumbering.py" (anchor := code)
class Branch:
    def __init__(self, value, left=None, right=None):
        self.left = left
        self.value = value
        self.right = right
    def __repr__(self):
        return f'Branch({self.value!r}, left={self.left!r}, right={self.right!r})'

def number(tree):
    num = 0
    def helper(t):
        nonlocal num
        if t is None:
            return None
        else:
            new_left = helper(t.left)
            new_value = (num, t.value)
            num += 1
            new_right = helper(t.right)
            return Branch(left=new_left, value=new_value, right=new_right)

    return helper(tree)
```
Python에서 {anchorName aTree}`aTree`에 해당하는 트리를 다음과 같이 만들고
```includePython "../examples/inorder_python/inordernumbering.py" (anchor := a_tree)
a_tree = Branch("d",
                left=Branch("c",
                            left=Branch("a", left=None, right=Branch("b")),
                            right=None),
                right=Branch("e"))
```
번호를 매기면 다음 결과를 얻는다.
```command inorderpy "inorder_python" (prompt := ">>> ") (show := "number(a_tree)")
python3 inordernumbering.py
```
```commandOut inorderpy "python3 inordernumbering.py"
Branch((3, 'd'), left=Branch((2, 'c'), left=Branch((0, 'a'), left=None, right=Branch((1, 'b'), left=None, right=None)), right=None), right=Branch((4, 'e'), left=None, right=None))
```
:::


Lean에는 가변 변수가 없지만 다른 방법이 있다. 밖에서 볼 때 가변 변수에서 중요한 값은 두 가지다. 함수를 호출할 때의 값과 함수가 반환될 때의 값이다. 따라서 가변 변수를 쓰는 함수를, 변수의 초깃값을 인수로 받아 변수의 최종값과 함수의 결과를 쌍으로 돌려주는 함수로 볼 수 있다. 이 최종값을 다음 단계의 인수로 넘기면 된다.

:::paragraph
Python 예제에서는 바깥 함수가 가변 변수를 만들고 안쪽 보조 함수가 그 값을 바꾼다. Lean에서도 바깥 함수가 변수의 초깃값을 제공하고 함수의 결과를 명시적으로 반환한다. 안쪽 보조 함수는 번호를 매긴 트리를 계산하면서 변수의 값을 다음 단계에 넘긴다.

```anchor numberDirect
def number (t : BinTree α) : BinTree (Nat × α) :=
  let rec helper (n : Nat) : BinTree α → (Nat × BinTree (Nat × α))
    | BinTree.leaf => (n, BinTree.leaf)
    | BinTree.branch left x right =>
      let (k, numberedLeft) := helper n left
      let (i, numberedRight) := helper (k + 1) right
      (i, BinTree.branch numberedLeft (k, x) numberedRight)
  (helper 0 t).snd
```
이 코드에서도 {moduleName}`none`를 전달하는 {anchorName first}`Option` 코드, {anchorName exceptNames (show := error)}`Except.error`를 전달하는 {anchorName exceptNames}`Except` 코드, 로그를 모으는 {moduleName}`WithLog` 코드에서처럼 두 일이 한데 섞여 있다. 바로 카운터의 값을 전달하는 일과 실제로 트리를 순회해 결과를 구하는 일이다. 앞에서처럼 {anchorName andThenState}`andThen`이라는 보조 함수를 정의해 한 계산 단계의 상태를 다음 단계로 넘길 수 있다. 우선 입력 상태를 인수로 받아 출력 상태와 값을 함께 반환하는 패턴에 이름을 붙이자.

```anchor State
def State (σ : Type) (α : Type) : Type :=
  σ → (σ × α)
```
:::

:::paragraph
{anchorName State}`State`에서 {anchorName okState}`ok`는 입력 상태를 그대로 두고 주어진 값과 함께 반환하는 함수다.
```anchor okState
def ok (x : α) : State σ α :=
  fun s => (s, x)
```
:::

:::paragraph
가변 변수를 다루는 기본 연산은 두 가지다. 값을 읽는 연산과 새 값으로 바꾸는 연산이다. 현재 값을 읽는 함수는 입력 상태를 그대로 출력 상태로 삼고, 반환할 값의 자리에도 같은 값을 넣는다.
```anchor get
def get : State σ σ :=
  fun s => (s, s)
```
새 값을 쓰는 함수는 입력 상태를 무시하고 주어진 새 값을 출력 상태로 삼는다.
```anchor set
def set (s : σ) : State σ Unit :=
  fun _ => (s, ())
```
:::

:::paragraph
마지막으로 상태를 쓰는 계산 두 개를 차례로 실행하려면 첫 번째 함수를 적용해 출력 상태와 반환값을 구하고, 그 둘을 다음 함수에 넘긴다.

```anchor andThenState
def andThen (first : State σ α) (next : α → State σ β) : State σ β :=
  fun s =>
    let (s', x) := first s
    next x s'

infixl:55 " ~~> " => andThen
```
:::

:::paragraph
{anchorName State}`State`와 보조 함수들을 이용하면 변경 가능한 지역 상태를 흉내 낼 수 있다.

```anchor numberMonadicish
def number (t : BinTree α) : BinTree (Nat × α) :=
  let rec helper : BinTree α → State Nat (BinTree (Nat × α))
    | BinTree.leaf => ok BinTree.leaf
    | BinTree.branch left x right =>
      helper left ~~> fun numberedLeft =>
      get ~~> fun n =>
      set (n + 1) ~~> fun () =>
      helper right ~~> fun numberedRight =>
      ok (BinTree.branch numberedLeft (n, x) numberedRight)
  (helper t 0).snd
```
{anchorName State}`State`는 지역 변수 하나만 흉내 내므로 {anchorName get}`get`과 {anchorName set}`set`에서 변수의 이름을 따로 지정할 필요가 없다.
:::

## 함수형 설계 패턴으로서의 모나드
%%%
tag := "monad-as-design-pattern"
%%%

지금까지 살펴본 예에는 다음 요소가 있었다.
 * {anchorName first}`Option`, {anchorTerm okExcept}`Except ε`, {anchorTerm save}`WithLog α`, {anchorTerm andThenState}`State σ` 같은 다형 타입
 * 이 타입을 쓰는 프로그램을 차례로 실행할 때 반복되는 일을 맡는 연산 {lit}`andThen`
 * 어떤 의미에서는 이 타입을 가장 평범하게 사용하는 연산 {lit}`ok`
 * {moduleName}`none`, {anchorName failExcept}`fail`, {anchorName save}`save`, {anchorName get}`get`처럼 이 타입을 사용하는 여러 방식에 이름을 붙인 연산들

이런 형식의 API를 {termAnchor "--tech-term-monad"}[]{deftech (key := "monad")}[*모나드*](monad)라고 한다. 모나드라는 개념은 수학의 한 분야인 범주론에서 왔지만, 프로그래밍에 모나드를 쓰는 데 범주론 지식이 필요하지는 않다. 핵심은 각각의 모나드가 순수 함수형 언어인 Lean이 제공하는 도구로 특정한 종류의 부수 효과를 표현한다는 점이다. 예를 들어 {anchorName first}`Option`은 {moduleName}`none`를 반환해 실패할 수 있는 프로그램을, {moduleName}`Except`는 예외를 던질 수 있는 프로그램을 나타낸다. {moduleName}`WithLog`는 실행 중에 로그를 모으는 프로그램을, {anchorName State}`State`는 가변 변수 하나를 쓰는 프로그램을 나타낸다.

{include 1 FPLean.Monads.Class}

{include 1 FPLean.Monads.Arithmetic}

{include 1 FPLean.Monads.Do}

{include 1 FPLean.Monads.IO}

{include 1 FPLean.Monads.Conveniences}

{include 1 FPLean.Monads.Summary}
