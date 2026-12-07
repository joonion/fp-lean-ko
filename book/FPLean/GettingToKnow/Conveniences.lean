module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"


#doc (Manual) "그 밖의 편의 기능" =>
%%%
file := "Additional-Conveniences"
tag := "getting-to-know-conveniences"
%%%

Lean에는 프로그램을 훨씬 간결하게 작성할 수 있는 편의 기능이 여럿 있다.

# 암시적 매개변수 자동 도입
%%%
tag := "automatic-implicit-parameters"
%%%

:::paragraph
Lean에서 다형적 함수를 작성할 때는 보통 *암시적 매개변수*(implicit parameter)를 일일이 선언할 필요가 없다. 이름을 쓰기만 해도 된다.
Lean이 그 이름의 타입을 알아낼 수 있으면 암시적 매개변수로 자동 추가한다.
따라서 앞에서 본 {anchorName lengthImp}`length`의 정의를

```anchor lengthImp
def length {α : Type} (xs : List α) : Nat :=
  match xs with
  | [] => 0
  | y :: ys => Nat.succ (length ys)
```

{anchorTerm lengthImp}`{α : Type}` 없이 다음처럼 쓸 수 있다.

```anchor lengthImpAuto
def length (xs : List α) : Nat :=
  match xs with
  | [] => 0
  | y :: ys => Nat.succ (length ys)
```

암시적 매개변수가 많은 다형적 정의를 이 방법으로 크게 간소화할 수 있다.

:::

# 패턴 매칭으로 함수 정의하기
%%%
tag := "pattern-matching-definitions"
%%%

{kw}`def`로 함수를 정의할 때 인수에 이름을 붙인 다음 곧바로 그 인수에 패턴 매칭하는 일이 흔하다.
예를 들어 {anchorName lengthImpAuto}`length`의 인수 {anchorName lengthImpAuto}`xs`는 {kw}`match`에서만 쓰인다.
이럴 때는 인수에 이름을 붙이지 않고 {kw}`match` 식의 각 분기를 곧바로 적어도 된다.

:::paragraph
먼저 인수 타입들을 콜론 오른쪽으로 옮겨 반환 타입 자리에 함수 타입을 적는다.
예를 들어 {anchorName lengthMatchDef}`length`의 타입은 {anchorTerm lengthMatchDef}`List α → Nat`이다.
그런 다음 {lit}`:=` 대신 패턴 매칭의 각 분기를 적는다.

```anchor lengthMatchDef
def length : List α → Nat
  | [] => 0
  | y :: ys => Nat.succ (length ys)
```

인수가 여러 개인 함수도 이 구문으로 정의할 수 있다.
그때는 각 인수의 패턴을 쉼표로 구분한다.
예를 들어 {anchorName drop}`drop`은 수 $`n`과 리스트를 받아 앞에서 $`n`개의 원소를 제거한 리스트를 반환한다.

```anchor drop
def drop : Nat → List α → List α
  | Nat.zero, xs => xs
  | _, [] => []
  | Nat.succ n, x :: xs => drop n xs
```

:::

:::paragraph

같은 정의 안에서 이름 있는 인수와 패턴을 함께 쓸 수도 있다.
예를 들어 기본값과 선택적 값을 받아, 선택적 값이 {anchorName fromOption}`none`이면 기본값을 반환하는 함수는 다음처럼 작성한다.

```anchor fromOption
def fromOption (default : α) : Option α → α
  | none => default
  | some x => x
```

표준 라이브러리에서는 이 함수를 {anchorTerm fragments}`Option.getD`라고 하며, 점 표기법으로 호출할 수 있다.

```anchor getD
#eval (some "salmonberry").getD ""
```


```anchorInfo getD
"salmonberry"
```


```anchor getDNone
#eval none.getD ""
```


```anchorInfo getDNone
""
```

:::

# 지역 정의
%%%
tag := "local-definitions"
%%%

계산 과정에서 얻은 중간 결과에 이름을 붙이면 유용할 때가 많다.
중간값 자체가 의미 있는 개념을 나타내는 경우에는 이름을 명시하면 프로그램을 읽기 쉽다.
또 중간값을 여러 번 쓸 때도 있다. 대다수 언어에서처럼 Lean에서도 같은 코드를 두 번 쓰면 두 번 계산한다. 결과를 변수에 저장해 두면 한 번 계산한 값을 다시 쓸 수 있다.

:::paragraph

예를 들어 {anchorName unzipBad}`unzip`은 쌍의 리스트를 리스트의 쌍으로 바꾸는 함수다.
입력이 빈 리스트이면 {anchorName unzipBad}`unzip`의 결과는 빈 리스트 두 개의 쌍이다.
입력의 머리에 쌍이 있으면 먼저 나머지 리스트를 둘로 분리한 다음 그 쌍의 두 필드를 각각 알맞은 쪽에 붙인다.
다음 {anchorName unzipBad}`unzip`의 정의는 이 설명을 그대로 옮긴 것이다.

```anchor unzipBad
def unzip : List (α × β) → List α × List β
  | [] => ([], [])
  | (x, y) :: xys =>
    (x :: (unzip xys).fst, y :: (unzip xys).snd)
```

아쉽게도 이 코드는 필요 이상으로 느리다.
입력 리스트에서 원소 하나를 처리할 때마다 재귀 호출을 두 번 하므로 실행 시간이 입력 길이에 따라 지수적으로 늘어난다.
그런데 두 재귀 호출의 결과는 똑같다. 굳이 두 번 호출할 이유가 없다.
:::

:::paragraph
Lean에서는 {kw}`let`으로 재귀 호출의 결과에 이름을 붙여 저장할 수 있다.
{kw}`let`을 쓰는 *지역 정의*(local definition)는 {kw}`def`를 쓰는 최상위 정의와 비슷하다. 지역에서 쓸 이름, 필요한 경우 매개변수, 타입 시그니처를 차례로 적고 {lit}`:=` 뒤에 정의의 본문을 적는다.
이 지역 정의를 쓸 수 있는 식을 {kw}`let` 식의 _본문_이라고 한다. 본문은 새 줄에서 시작하며, 시작 열이 {kw}`let` 키워드의 시작 열과 같거나 그보다 왼쪽이어야 한다.
{anchorName unzip}`unzip`에 {kw}`let`을 적용하면 다음과 같다.

```anchor unzip
def unzip : List (α × β) → List α × List β
  | [] => ([], [])
  | (x, y) :: xys =>
    let unzipped : List α × List β := unzip xys
    (x :: unzipped.fst, y :: unzipped.snd)
```

{kw}`let`을 한 줄에 쓰려면 지역 정의와 본문 사이에 세미콜론을 넣는다.
:::

:::paragraph
데이터 타입의 모든 경우를 패턴 하나로 처리할 수 있다면 {kw}`let`을 쓰는 지역 정의에서도 패턴 매칭을 할 수 있다.
{anchorName unzip}`unzip`에서는 재귀 호출의 결과가 쌍이다.
쌍에는 생성자가 하나뿐이므로 이름 {anchorName unzip}`unzipped` 대신 쌍 패턴을 쓸 수 있다.

```anchor unzipPat
def unzip : List (α × β) → List α × List β
  | [] => ([], [])
  | (x, y) :: xys =>
    let (xs, ys) : List α × List β := unzip xys
    (x :: xs, y :: ys)
```

{kw}`let`에 패턴을 적절히 활용하면 접근 함수를 일일이 호출할 때보다 코드를 읽기 쉽다.
:::

:::paragraph
{kw}`let`과 {kw}`def`의 가장 큰 차이는 재귀적인 {kw}`let` 정의에는 반드시 {kw}`let rec`라고 명시해야 한다는 점이다.
예를 들어 리스트의 순서를 뒤집는 함수는 다음처럼 재귀 보조 함수를 써서 정의할 수 있다.

```anchor reverse
def reverse (xs : List α) : List α :=
  let rec helper : List α → List α → List α
    | [], soFar => soFar
    | y :: ys, soFar => helper ys (y :: soFar)
  helper xs []
```

보조 함수는 입력 리스트를 따라가면서 원소를 하나씩 {anchorName reverse}`soFar`로 옮긴다.
입력의 끝에 도달하면 {anchorName reverse}`soFar`에는 입력 리스트의 원소가 역순으로 들어 있다.
:::

# 타입 추론
%%%
tag := "type-inference"
%%%

:::paragraph
Lean은 많은 경우 식의 타입을 자동으로 알아낸다.
이때는 {kw}`def`를 쓰는 최상위 정의와 {kw}`let`을 쓰는 지역 정의 모두 타입을 생략할 수 있다.
예를 들어 {anchorName unzipNT}`unzip`를 재귀 호출한 결과에는 타입을 명시하지 않아도 된다.

```anchor unzipNT
def unzip : List (α × β) → List α × List β
  | [] => ([], [])
  | (x, y) :: xys =>
    let unzipped := unzip xys
    (x :: unzipped.fst, y :: unzipped.snd)
```

:::

대체로 문자열이나 수 같은 리터럴 값의 타입은 생략해도 된다. 다만 수 리터럴에는 Lean이 의도보다 더 구체적인 타입을 고를 수 있다.
함수 적용의 타입도 보통 Lean이 알아낸다. 이미 함수의 인수 타입과 반환 타입을 알고 있기 때문이다.
함수를 정의할 때 반환 타입은 생략할 수 있는 경우가 많지만 매개변수의 타입은 대개 명시해야 한다.
위 예의 {anchorName unzipNT}`unzipped`처럼 함수가 아닌 정의는 본문의 타입을 생략할 수 있다면 정의의 타입도 생략할 수 있다. 여기서 본문은 함수 적용이다.

:::paragraph
{kw}`match` 식을 명시적으로 쓰면 {anchorName unzipNRT}`unzip`의 반환 타입도 생략할 수 있다.

```anchor unzipNRT
def unzip (pairs : List (α × β)) :=
  match pairs with
  | [] => ([], [])
  | (x, y) :: xys =>
    let unzipped := unzip xys
    (x :: unzipped.fst, y :: unzipped.snd)
```

:::

:::paragraph

대체로 타입을 명시할지 망설여진다면 적는 쪽이 좋다.
첫째, 타입은 코드를 작성할 때 무엇을 가정했는지 독자에게 알려 준다. Lean이 알아낼 수 있는 타입이라도 적어 두면 독자가 매번 Lean에 묻지 않고 코드를 읽을 수 있다.
둘째, 타입을 명시하면 오류가 난 곳을 찾기 쉽다. 타입을 구체적으로 적을수록 오류 메시지가 더 정확한 단서를 줄 수 있다. Lean처럼 타입 체계의 표현력이 뛰어난 언어에서는 특히 중요하다.
셋째, 타입을 명시하면 프로그램을 처음 작성할 때도 도움이 된다. 타입은 명세이고, 컴파일러의 피드백은 명세에 맞는 프로그램을 작성하는 데 도움이 된다.
끝으로 Lean은 주어진 정보로 할 수 있는 만큼 타입을 추론한다. 타입 체계의 표현력이 풍부해서 모든 식에 ‘최선의 타입’이나 가장 일반적인 타입이 있는 것은 아니다.
따라서 Lean이 어떤 타입을 찾아냈어도 지금 쓰려는 목적에 _맞는_ 타입이라는 보장은 없다. 예를 들어 {anchorTerm fourteenNat}`14`는 {anchorName length1}`Nat`일 수도, {anchorName fourteenInt}`Int`일 수도 있다.

```anchor fourteenNat
#check 14
```


```anchorInfo fourteenNat
14 : Nat
```


```anchor fourteenInt
#check (14 : Int)
```

```anchorInfo fourteenInt
14 : Int
```

:::

:::paragraph
타입을 생략하면 이해하기 어려운 오류 메시지가 나오기도 한다.
다음처럼 {anchorName unzipNoTypesAtAll}`unzip`의 정의에서 타입을 모두 생략하면

```anchor unzipNoTypesAtAll
def unzip pairs :=
  match pairs with
  | [] => ([], [])
  | (x, y) :: xys =>
    let unzipped := unzip xys
    (x :: unzipped.fst, y :: unzipped.snd)
```

{kw}`match` 식에 관한 메시지가 나온다.

```anchorError unzipNoTypesAtAll
Invalid match expression: This pattern contains metavariables:
  []
```

{kw}`match`가 검사할 값의 타입을 알아야 하는데 그 정보를 얻을 수 없기 때문이다.
오류 메시지의 {lit}`?m.XYZ`는 프로그램에서 아직 결정하지 못한 부분인 ‘메타변수’를 나타낸다. 메타변수는 {ref "polymorphism"}[다형성 절]에서 살펴보았다.
이 프로그램에서는 인수의 타입을 명시해야 한다.
:::

:::paragraph
아주 간단한 프로그램에서도 타입을 적어야 할 때가 있다.
예를 들어 항등 함수는 어떤 인수를 받든 그 인수를 그대로 반환한다.
인수와 타입을 명시하면 다음과 같다.

```anchor idA
def id (x : α) : α := x
```

반환 타입은 Lean이 스스로 알아낼 수 있다.

```anchor idB
def id (x : α) := x
```

하지만 인수의 타입까지 생략하면 오류가 난다.

```anchor identNoTypes
def id x := x
```


```anchorError identNoTypes
Failed to infer type of binder `x`
```
:::

대체로 ‘failed to infer’ 같은 문구가 나오거나 메타변수를 언급하는 메시지가 나오면 타입을 더 명시해야 하는 경우가 많다.
특히 Lean을 배우는 동안에는 타입을 대부분 적어 두는 편이 도움이 된다.

# 동시 패턴 매칭
%%%
tag := "simultaneous-matching"
%%%

:::paragraph

패턴 매칭을 쓰는 함수 정의처럼 패턴 매칭 식에서도 여러 값을 한꺼번에 검사할 수 있다.
정의할 때와 마찬가지로 검사할 식들을 쉼표로 구분하고, 그에 대응하는 패턴들도 쉼표로 구분한다.
다음은 동시 패턴 매칭을 쓴 {anchorName dropMatch}`drop`의 정의다.

```anchor dropMatch
def drop (n : Nat) (xs : List α) : List α :=
  match n, xs with
  | Nat.zero, ys => ys
  | _, [] => []
  | Nat.succ n , y :: ys => drop n ys
```

:::

:::paragraph

동시 패턴 매칭은 쌍에 패턴 매칭하는 것과 비슷해 보이지만 중요한 차이가 있다.
Lean은 검사 대상 식과 각 패턴의 관계를 추적한다. 이 정보는 종료성을 검사하거나 정적으로 알아낸 타입 정보를 다른 식에 전달하는 데 쓰인다.
다음 {anchorName sameLengthPair}`sameLength`에서는 두 값을 중간에 쌍으로 묶은 탓에 {anchorName sameLengthPair}`xs`와 {anchorTerm sameLengthPair}`x :: xs'`의 관계가 드러나지 않는다. 그 결과 *종료성 검사기*(termination checker)가 정의를 거부한다.

```anchor sameLengthPair
def sameLength (xs : List α) (ys : List β) : Bool :=
  match (xs, ys) with
  | ([], []) => true
  | (x :: xs', y :: ys') => sameLength xs' ys'
  | _ => false
```

```anchorError sameLengthPair
fail to show termination for
  sameLength
with errors
failed to infer structural recursion:
Not considering parameter α of sameLength:
  it is unchanged in the recursive calls
Not considering parameter β of sameLength:
  it is unchanged in the recursive calls
Cannot use parameter xs:
  failed to eliminate recursive application
    sameLength xs' ys'
Cannot use parameter ys:
  failed to eliminate recursive application
    sameLength xs' ys'


Could not find a decreasing measure.
The basic measures relate at each recursive call as follows:
(<, ≤, =: relation proved, ? all proofs failed, _: no proof attempted)
              xs ys
1) 1748:28-46  ?  ?
Please use `termination_by` to specify a decreasing measure.
```

두 리스트에 동시에 패턴 매칭하면 Lean이 정의를 받아들인다.

```anchor sameLengthOk2
def sameLength (xs : List α) (ys : List β) : Bool :=
  match xs, ys with
  | [], [] => true
  | x :: xs', y :: ys' => sameLength xs' ys'
  | _, _ => false
```

:::

# 자연수 패턴
%%%
tag := "natural-number-patterns"
%%%

:::paragraph

{ref "datatypes-and-patterns"}[데이터 타입과 패턴] 절에서는 {anchorName even}`even`을 다음과 같이 정의했다.

```anchor even
def even (n : Nat) : Bool :=
  match n with
  | Nat.zero => true
  | Nat.succ k => not (even k)
```

리스트 패턴을 쓸 때 {anchorName length1}`List.cons`나 {anchorName length1}`List.nil`을 직접 쓰는 것보다 읽기 쉬운 전용 구문이 있듯이, 자연수 패턴에도 수 리터럴과 {anchorTerm evenFancy}`+`를 쓸 수 있다.
예를 들어 {anchorName evenFancy}`even`을 다음처럼 정의해도 된다.

```anchor evenFancy
def even : Nat → Bool
  | 0 => true
  | n + 1 => not (even n)
```

이 표기에서 {anchorTerm evenFancy}`+` 패턴의 두 인수는 서로 다른 역할을 한다.
왼쪽 인수(위의 {anchorName evenFancy}`n`)는 내부적으로 {anchorName even}`Nat.succ` 패턴을 여러 겹 씌울 대상이 되고, 오른쪽 인수(위의 {anchorTerm evenFancy}`1`)는 {anchorName even}`Nat.succ`를 몇 겹 씌울지 정한다.
예를 들어 {anchorName explicitHalve}`Nat`을 2로 나누어 나머지를 버리는 {anchorName explicitHalve}`halve`의 패턴을 다음처럼 생성자로 직접 쓸 수도 있고,

```anchor explicitHalve
def halve : Nat → Nat
  | Nat.zero => 0
  | Nat.succ Nat.zero => 0
  | Nat.succ (Nat.succ n) => halve n + 1
```

수 리터럴과 {anchorTerm halve}`+`로 바꿔 쓸 수도 있다.

```anchor halve
def halve : Nat → Nat
  | 0 => 0
  | 1 => 0
  | n + 2 => halve n + 1
```

두 정의는 내부적으로 완전히 같다.
연산 순서에 유의하자. {anchorTerm halve}`halve n + 1`은 {anchorTerm halveParens}`(halve n) + 1`과 같고, {anchorTerm halveParens}`halve (n + 1)`와는 다르다.

:::

:::paragraph

이 구문에서 {anchorTerm halveFlippedPat}`+`의 두 번째 인수는 항상 {anchorName halveFlippedPat}`Nat` 리터럴이어야 한다.
덧셈은 교환법칙을 만족하지만 패턴에서 인수의 순서를 바꾸면 다음과 같은 오류가 날 수 있다.

```anchor halveFlippedPat
def halve : Nat → Nat
  | 0 => 0
  | 1 => 0
  | 2 + n => halve n + 1
```

```anchorError halveFlippedPat
Invalid pattern(s): `n` is an explicit pattern variable, but it only occurs in positions that are inaccessible to pattern matching:
  .(Nat.add 2 n)
```

이 제약 덕분에 Lean은 패턴에 쓰인 모든 {anchorTerm halveFlippedPat}`+` 표기를 내부의 {anchorName even}`Nat.succ`로 바꿀 수 있고, 언어의 내부 구조도 단순하게 유지할 수 있다.

:::

# 익명 함수
%%%
tag := "anonymous-functions"
%%%

:::paragraph

Lean에서 함수를 꼭 최상위에 정의할 필요는 없다.
함수를 식으로 만들 때는 {kw}`fun` 구문을 쓴다.
함수 식은 {kw}`fun` 키워드로 시작하고 그 뒤에 매개변수를 하나 이상 적는다. 매개변수와 반환할 식 사이에는 {lit}`=>`를 쓴다.
예를 들어 수에 1을 더하는 함수는 다음처럼 쓴다.

```anchor incr
#check fun x => x + 1
```

```anchorInfo incr
fun x => x + 1 : Nat → Nat
```

타입은 {kw}`def`에서와 마찬가지로 소괄호와 콜론을 써서 명시한다.

```anchor incrInt
#check fun (x : Int) => x + 1
```


```anchorInfo incrInt
fun x => x + 1 : Int → Int
```

암시적 매개변수도 마찬가지로 중괄호 안에 쓸 수 있다.

```anchor identLambda
#check fun {α : Type} (x : α) => x
```

```anchorInfo identLambda
fun {α} x => x : {α : Type} → α → α
```

이런 *익명 함수*(anonymous function) 식을 흔히 *람다 식*(lambda expression)이라고 부른다. 프로그래밍 언어를 수학적으로 기술할 때는 보통 Lean의 {kw}`fun` 키워드 자리에 그리스 문자 λ(람다)를 쓰기 때문이다.
Lean에서도 {kw}`fun` 대신 {kw}`λ`를 쓸 수 있지만 보통은 {kw}`fun`을 쓴다.

:::

:::paragraph

익명 함수에서도 {kw}`def`와 마찬가지로 여러 패턴을 나열할 수 있다.
예를 들어 자연수의 전임자가 있으면 그 값을 반환하는 함수는 다음처럼 쓴다.

```anchor predHuh
#check fun
  | 0 => none
  | n + 1 => some n
```


```anchorInfo predHuh
fun x =>
  match x with
  | 0 => none
  | n.succ => some n : Nat → Option Nat
```

Lean이 보여 주는 함수에는 이름을 붙인 인수와 {kw}`match` 식이 있다는 점에 주목하자.
Lean은 편의를 위한 여러 축약 표기를 내부에서 더 단순한 구문으로 바꾸는데, 이렇게 내부 표현이 드러날 때가 있다.

:::

:::paragraph

인수를 받는 {kw}`def` 정의는 함수 식으로 다시 쓸 수 있다.
예를 들어 인수를 두 배로 만드는 함수는 다음처럼 작성할 수 있다.

```anchor doubleLambda
def double : Nat → Nat := fun
  | 0 => 0
  | k + 1 => double k + 2
```


{anchorEvalStep incrSteps 0}`fun x => x + 1`처럼 아주 간단한 익명 함수는 함수 자체보다 함수를 만드는 구문이 더 길기도 하다.
이 예에서 공백을 빼고 세면 함수를 도입하는 데 여섯 글자를 쓰지만 본문은 세 글자뿐이다.
Lean에는 이런 경우에 쓸 축약 표기가 있다.
소괄호로 감싼 식에서 가운뎃점 {anchorTerm incrSteps}`·`이 매개변수 자리를 나타내고, 괄호 안의 식이 함수 본문이 된다.
따라서 위 함수는 {anchorEvalStep incrSteps 1}`(· + 1)`로도 쓸 수 있다.
:::

:::paragraph

가운뎃점은 자신을 감싸는 _가장 가까운_ 소괄호를 함수로 만든다.
예를 들어 {anchorEvalStep funPair 0}`(· + 5, 3)`은 두 수의 쌍을 반환하는 함수이고 {anchorEvalStep pairFun 0}`((· + 5), 3)`은 함수와 수로 이루어진 쌍이다.
점이 여러 개면 왼쪽부터 차례로 매개변수가 된다.

```anchorEvalSteps twoDots
(· , ·) 1 2
===>
(1, ·) 2
===>
(1, 2)
```

익명 함수는 {kw}`def`나 {kw}`let`으로 정의한 함수와 똑같이 적용할 수 있다.
{anchor applyLambda}`#eval (fun x => x + x) 5`의 결과는 다음과 같고,

```anchorInfo applyLambda
10
```

{anchor applyCdot}`#eval (· * 2) 5`의 결과는 다음과 같다.

```anchorInfo applyCdot
10
```

:::

# 이름 공간
%%%
tag := "namespaces"
%%%

Lean의 모든 이름은 이름들의 모음인 *이름 공간*(namespace)에 속한다.
이름 공간은 {lit}`.`으로 구분한다. 예를 들어 {anchorName fragments}`List.map`은 {lit}`List` 이름 공간의 {anchorName fragments}`map`을 가리킨다.
서로 다른 이름 공간에 속하면 이름의 나머지 부분이 같아도 충돌하지 않는다. 따라서 {anchorName fragments}`List.map`과 {anchorName fragments}`Array.map`은 다른 이름이다.
이름 공간을 중첩할 수도 있다. {lit}`Project.Frontend.User.loginTime`은 중첩된 이름 공간 {lit}`Project.Frontend.User`의 {lit}`loginTime`이다.

:::paragraph
이름 공간 안에 이름을 직접 정의할 수 있다.
예를 들어 {anchorName even}`Nat` 이름 공간에 {anchorName fragments}`double`이라는 이름을 정의해 보자.

```anchor NatDouble
def Nat.double (x : Nat) : Nat := x + x
```

{anchorName even}`Nat`은 타입의 이름이기도 하므로 {anchorName even}`Nat` 타입의 식에는 점 표기법으로 {anchorName fragments}`Nat.double`을 호출할 수 있다.

```anchor NatDoubleFour
#eval (4 : Nat).double
```

```anchorInfo NatDoubleFour
8
```

:::

:::paragraph

이름 공간 안에 이름을 직접 정의하는 것 외에도 {kw}`namespace`와 {kw}`end` 명령으로 여러 선언을 한 이름 공간에 묶을 수 있다.
예를 들어 다음 코드는 {lit}`NewNamespace` 이름 공간에 {anchorName NewNamespace}`triple`과 {anchorName NewNamespace}`quadruple`를 정의한다.

```anchor NewNamespace
namespace NewNamespace
def triple (x : Nat) : Nat := 3 * x
def quadruple (x : Nat) : Nat := 2 * x + 2 * x
end NewNamespace
```

이들을 참조하려면 이름 앞에 {lit}`NewNamespace.`을 붙인다.

```anchor tripleNamespace
#check NewNamespace.triple
```

```anchorInfo tripleNamespace
NewNamespace.triple (x : Nat) : Nat
```


```anchor quadrupleNamespace
#check NewNamespace.quadruple
```

```anchorInfo quadrupleNamespace
NewNamespace.quadruple (x : Nat) : Nat
```

:::

:::paragraph
이름 공간을 _열면_ 그 안에 있는 이름을 쓸 때 이름 공간을 일일이 적지 않아도 된다.
식 앞에 {kw}`open` {lit}`MyNamespace `{kw}`in`을 쓰면 그 식 안에서 {lit}`MyNamespace`의 이름들을 쓸 수 있다.
예를 들어 {anchorName quadrupleOpenDef}`timesTwelve`에서는 {anchorTerm NewNamespace}`NewNamespace`를 열고 {anchorName quadrupleOpenDef}`quadruple`과 {anchorName quadrupleOpenDef}`triple`을 모두 쓴다.

```anchor quadrupleOpenDef
def timesTwelve (x : Nat) :=
  open NewNamespace in
  quadruple (triple x)
```

:::

:::paragraph
명령 앞에서도 이름 공간을 열 수 있다.
이렇게 하면 한 식을 넘어 명령 전체에서 해당 이름 공간의 내용을 참조할 수 있다.
명령 앞에 {kw}`open`{lit}` ... `{kw}`in`을 놓으면 된다.

```anchor quadrupleNamespaceOpen
open NewNamespace in
#check quadruple
```

```anchorInfo quadrupleNamespaceOpen
NewNamespace.quadruple (x : Nat) : Nat
```

함수 시그니처에는 이름 공간을 모두 포함한 이름이 표시된다.
파일의 나머지 _모든_ 명령에 대해 이름 공간을 열 수도 있다.
최상위에서 {kw}`open`을 쓸 때 {kw}`in`을 생략하면 된다.

:::

# {lit}`if let`
%%%
tag := "if-let"
%%%

:::paragraph
합 타입의 값을 처리할 때는 여러 생성자 중 하나에만 관심이 있는 경우가 많다.
예를 들어 Markdown의 인라인 요소 일부를 나타내는 다음 타입을 보자.

```anchor Inline
inductive Inline : Type where
  | lineBreak
  | string : String → Inline
  | emph : Inline → Inline
  | strong : Inline → Inline
```

문자열 요소를 알아보고 그 내용을 꺼내는 함수는 다음과 같이 작성할 수 있다.

```anchor inlineStringHuhMatch
def Inline.string? (inline : Inline) : Option String :=
  match inline with
  | Inline.string s => some s
  | _ => none
```

:::

:::paragraph
이 함수의 본문을 쓰는 또 다른 방법은 {kw}`if`와 {kw}`let`을 함께 쓰는 것이다.

```anchor inlineStringHuh
def Inline.string? (inline : Inline) : Option String :=
  if let Inline.string s := inline then
    some s
  else none
```

앞에서 본 패턴 매칭 {kw}`let` 구문과 매우 비슷하다.
다만 {kw}`else` 분기에서 나머지 경우를 처리하므로 합 타입에도 쓸 수 있다.
문맥에 따라 {kw}`match`보다 {kw}`if let`으로 쓰는 편이 읽기 쉬울 수 있다.

:::

# 구조체의 위치 인수
%%%
tag := "positional-structure-arguments"
%%%

{ref "structures"}[구조체 절]에서는 구조체 값을 만드는 두 방법을 살펴보았다.
 1. {anchorTerm pointCtor}`Point.mk 1 2`처럼 생성자를 직접 호출한다.
 2. {anchorTerm pointBraces}`{ x := 1, y := 2 }`처럼 중괄호 표기법을 쓴다.

어떤 상황에서는 필드 이름 대신 위치로 인수를 전달하되 생성자 이름도 직접 쓰지 않는 편이 편리하다.
예를 들어 비슷한 구조체라도 각각 정의하면 문제의 서로 다른 개념을 구분할 수 있는데, 코드를 읽을 때는 이들을 사실상 튜플로 보는 편이 자연스러울 수 있다.
그럴 때 인수를 꺾쇠괄호 {lit}`⟨`와 {lit}`⟩` 안에 적는다.
{anchorName pointBraces}`Point` 값은 {anchorTerm pointPos}`⟨1, 2⟩`처럼 쓸 수 있다.
여기서 주의하자! 이 괄호는 부등호 {lit}`<`와 {lit}`>`를 닮았지만 서로 다른 문자다.
각각 {lit}`\<`와 {lit}`\>`를 입력해서 쓸 수 있다.

:::paragraph
생성자 인수에 이름을 붙이는 중괄호 표기와 마찬가지로, 위치 표기도 Lean이 타입 명시나 프로그램에 있는 다른 타입 정보로 구조체의 타입을 알아낼 수 있을 때만 쓸 수 있다.
예를 들어 {anchorTerm pointPosEvalNoType}`#eval ⟨1, 2⟩`를 입력하면 다음 오류가 난다.

```anchorError pointPosEvalNoType
Invalid `⟨...⟩` notation: The expected type of this term could not be determined
```

타입 정보가 없어서 나는 오류다.
{anchorTerm pointPosWithType}`#eval (⟨1, 2⟩ : Point)`처럼 타입을 명시하면 해결된다.

```anchorInfo pointPosWithType
{ x := 1.000000, y := 2.000000 }
```

:::

# 문자열 보간
%%%
tag := "string-interpolation"
%%%

:::paragraph
Lean에서는 문자열 앞에 {kw}`s!`를 붙이면 문자열 안의 중괄호에 적은 식을 그 값으로 바꾼다. 이를 *문자열 보간*(string interpolation)이라고 한다.
Python의 {python}`f` 문자열이나 C#에서 {CSharp}`$`를 앞에 붙인 문자열과 비슷하다.
예를 들어 다음 식을 평가하면

```anchor interpolation
#eval s!"three fives is {NewNamespace.triple 5}"
```

다음과 같이 출력된다.

```anchorInfo interpolation
"three fives is 15"
```

:::

:::paragraph
모든 식을 문자열에 보간할 수 있는 것은 아니다.
예를 들어 함수를 보간하려고 하면 오류가 난다.

```anchor interpolationOops
#check s!"three fives is {NewNamespace.triple}"
```

이 식을 평가하면 다음 오류가 나온다.

```anchorError interpolationOops
failed to synthesize instance of type class
  ToString (Nat → Nat)

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

함수를 문자열로 변환하는 표준적인 방법이 없기 때문이다.
컴파일러는 여러 타입의 식을 평가한 결과를 어떻게 표시할지 기록한 표를 관리하듯이, 여러 타입의 값을 문자열로 변환하는 방법도 표로 관리한다.
{lit}`failed to synthesize instance`라는 메시지는 Lean 컴파일러가 해당 타입의 항목을 이 표에서 찾지 못했다는 뜻이다.
표에 새 항목을 추가하는 방법을 비롯해 이 기능이 어떻게 동작하는지는 {ref "type-classes"}[타입 클래스] 장에서 더 자세히 다룬다.
:::
