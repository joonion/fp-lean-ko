module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads.Class"

#doc (Manual) "예제: 모나드에서 산술식 평가하기" =>
%%%
file := "Example___-Arithmetic-in-Monads"
tag := "monads-arithmetic-example"
%%%

모나드를 쓰면 부수 효과가 없는 언어에서도 부수 효과가 있는 프로그램을 표현할 수 있다. 이렇게 말하면 순수 함수형 프로그래밍에 중요한 무언가가 빠져 있어서 평범한 프로그램 하나를 작성하는 데도 온갖 수고가 든다는 고백처럼 들릴 수 있다. {moduleName}`Monad` API를 쓰면 구문이 조금 번거로워지는 것은 사실이지만, 그만큼 중요한 이점이 두 가지 있다.
 1. 프로그램이 어떤 효과를 쓰는지 타입에 정직하게 밝혀야 한다. 타입 시그니처만 훑어봐도 무엇을 받아 무엇을 반환하는지는 물론, 프로그램이 할 수 있는 일 _전부_를 알 수 있다.
 2. 언어마다 제공하는 효과가 다르다. 예를 들어 예외를 제공하는 언어는 일부뿐이다. [여러 값을 탐색하는 Icon의 기능](https://www2.cs.arizona.edu/icon/)이나 Scheme과 Ruby의 연속처럼 독특한 효과를 제공하는 언어도 있다. 모나드로는 _어떤_ 효과든 표현할 수 있으므로 언어 개발자가 마련한 것에 구애받지 않고 자신이 만드는 응용 프로그램에 가장 알맞은 효과를 고를 수 있다.

여러 모나드에서 두루 쓸 만한 프로그램의 한 예가 산술식 평가기다.

# 산술식
%%%
tag := "monads-arithmetic-example-expr"
%%%

:::paragraph
산술식은 정수 리터럴이거나 두 식에 기본 이항 연산자를 적용한 식이다. 여기서 연산자는 덧셈, 뺄셈, 곱셈, 나눗셈이다.

```anchor ExprArith
inductive Expr (op : Type) where
  | const : Int → Expr op
  | prim : op → Expr op → Expr op → Expr op


inductive Arith where
  | plus
  | minus
  | times
  | div
```
:::

:::paragraph
식 {lit}`2 + 3`은 다음과 같이 나타낸다.

```anchor twoPlusThree
open Expr in
open Arith in
def twoPlusThree : Expr Arith :=
  prim plus (const 2) (const 3)
```
식 {lit}`14 / (45 - 5 * 9)`은 다음과 같이 나타낸다.
```anchor exampleArithExpr
open Expr in
open Arith in
def fourteenDivided : Expr Arith :=
  prim div (const 14)
    (prim minus (const 45)
      (prim times (const 5)
        (const 9)))
```
:::

# 식 평가하기
%%%
tag := "monads-arithmetic-example-eval"
%%%

:::paragraph
식에는 나눗셈이 들어갈 수 있고 0으로 나누는 연산은 정의되지 않으므로 평가가 실패할 수도 있다. 실패를 표현하는 한 가지 방법은 {anchorName evaluateOptionCommingled}`Option`을 쓰는 것이다.

```anchor evaluateOptionCommingled
def evaluateOption : Expr Arith → Option Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateOption e1 >>= fun v1 =>
    evaluateOption e2 >>= fun v2 =>
    match p with
    | Arith.plus => pure (v1 + v2)
    | Arith.minus => pure (v1 - v2)
    | Arith.times => pure (v1 * v2)
    | Arith.div => if v2 == 0 then none else pure (v1 / v2)
```
:::

:::paragraph
이 정의는 {anchorTerm MonadOptionExcept}`Monad Option` 인스턴스를 이용해 이항 연산자의 양쪽 식을 평가할 때 발생하는 실패를 전달한다. 그런데 이 함수에서는 두 가지 일이 뒤섞여 있다. 부분식을 평가하는 일과 그 결과에 이항 연산자를 적용하는 일이다. 함수를 둘로 나누어 개선해 보자.

```anchor evaluateOptionSplit
def applyPrim : Arith → Int → Int → Option Int
  | Arith.plus, x, y => pure (x + y)
  | Arith.minus, x, y => pure (x - y)
  | Arith.times, x, y => pure (x * y)
  | Arith.div, x, y => if y == 0 then none else pure (x / y)

def evaluateOption : Expr Arith → Option Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateOption e1 >>= fun v1 =>
    evaluateOption e2 >>= fun v2 =>
    applyPrim p v1 v2
```
:::

:::paragraph
{anchorTerm fourteenDivOption}`#eval evaluateOption fourteenDivided`을 실행하면 예상대로 {anchorInfo fourteenDivOption}`none`가 나온다. 오류 메시지로는 별 도움이 되지 않는다. {anchorName MonadOptionExcept}`none` 생성자를 직접 처리하는 대신 {lit}`>>=`로 코드를 작성했으므로, 조금만 수정하면 실패할 때 오류 메시지를 줄 수 있다.

```anchor evaluateExcept
def applyPrim : Arith → Int → Int → Except String Int
  | Arith.plus, x, y => pure (x + y)
  | Arith.minus, x, y => pure (x - y)
  | Arith.times, x, y => pure (x * y)
  | Arith.div, x, y =>
    if y == 0 then
      Except.error s!"Tried to divide {x} by zero"
    else pure (x / y)

def evaluateExcept : Expr Arith → Except String Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateExcept e1 >>= fun v1 =>
    evaluateExcept e2 >>= fun v2 =>
    applyPrim p v1 v2
```
달라진 점은 타입 시그니처에서 {anchorName Names}`Option` 대신 {anchorTerm evaluateExcept}`Except String`을 쓰고 실패하는 경우에 {anchorName evaluateM}`none` 대신 {anchorName evaluateExcept}`Except.error`를 쓴 것뿐이다. 평가기를 모나드에 대해 다형으로 만들고 {anchorName evaluateM}`applyPrim`을 인수로 넘기면, 평가기 하나로 두 가지 방식 모두 오류를 알릴 수 있다.

```anchor evaluateM
def applyPrimOption : Arith → Int → Int → Option Int
  | Arith.plus, x, y => pure (x + y)
  | Arith.minus, x, y => pure (x - y)
  | Arith.times, x, y => pure (x * y)
  | Arith.div, x, y =>
    if y == 0 then
      none
    else pure (x / y)

def applyPrimExcept : Arith → Int → Int → Except String Int
  | Arith.plus, x, y => pure (x + y)
  | Arith.minus, x, y => pure (x - y)
  | Arith.times, x, y => pure (x * y)
  | Arith.div, x, y =>
    if y == 0 then
      Except.error s!"Tried to divide {x} by zero"
    else pure (x / y)

def evaluateM [Monad m]
    (applyPrim : Arith → Int → Int → m Int) :
    Expr Arith → m Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateM applyPrim e1 >>= fun v1 =>
    evaluateM applyPrim e2 >>= fun v2 =>
    applyPrim p v1 v2
```
:::

{anchorName evaluateMOption}`applyPrimOption`과 함께 쓰면 첫 번째 평가기와 똑같이 동작한다.
```anchor evaluateMOption
#eval evaluateM applyPrimOption fourteenDivided
```
```anchorInfo evaluateMOption
none
```
마찬가지로 {anchorName evaluateMExcept}`applyPrimExcept`과 함께 쓰면 오류 메시지를 돌려주던 버전과 똑같이 동작한다.
```anchor evaluateMExcept
#eval evaluateM applyPrimExcept fourteenDivided
```
```anchorInfo evaluateMExcept
Except.error "Tried to divide 14 by zero"
```

:::paragraph
코드를 더 다듬을 여지가 있다. {anchorName evaluateMOption}`applyPrimOption`과 {anchorName evaluateMExcept}`applyPrimExcept`은 나눗셈을 처리하는 부분만 다르므로 그 부분을 평가기의 매개변수로 하나 더 빼낼 수 있다.

```anchor evaluateMRefactored
def applyDivOption (x : Int) (y : Int) : Option Int :=
    if y == 0 then
      none
    else pure (x / y)

def applyDivExcept (x : Int) (y : Int) : Except String Int :=
    if y == 0 then
      Except.error s!"Tried to divide {x} by zero"
    else pure (x / y)

def applyPrim [Monad m]
    (applyDiv : Int → Int → m Int) :
    Arith → Int → Int → m Int
  | Arith.plus, x, y => pure (x + y)
  | Arith.minus, x, y => pure (x - y)
  | Arith.times, x, y => pure (x * y)
  | Arith.div, x, y => applyDiv x y

def evaluateM [Monad m]
    (applyDiv : Int → Int → m Int) :
    Expr Arith → m Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateM applyDiv e1 >>= fun v1 =>
    evaluateM applyDiv e2 >>= fun v2 =>
    applyPrim applyDiv p v1 v2
```

이렇게 코드를 고쳐 쓰니 두 실행 경로에서 다른 점은 실패를 처리하는 방식뿐이라는 사실이 뚜렷이 드러난다.
:::

# 그 밖의 효과
%%%
tag := "monads-arithmetic-example-effects"
%%%

평가기에서 유용한 효과로 실패와 예외만 있는 것은 아니다. 나눗셈의 부수 효과는 실패뿐이지만, 식에 다른 기본 연산자를 추가하면 또 다른 효과를 표현할 수 있다.

첫 단계로 코드를 한 번 더 고쳐 기본 연산의 데이터 타입에서 나눗셈을 분리한다.

```anchor PrimCanFail
inductive Prim (special : Type) where
  | plus
  | minus
  | times
  | other : special → Prim special

inductive CanFail where
  | div
```
{anchorName PrimCanFail}`CanFail`이라는 이름에는 나눗셈으로 생기는 효과가 실패 가능성이라는 뜻이 담겨 있다.

두 번째 단계로 {anchorName evaluateMMorePoly}`evaluateM`에 전달하는 나눗셈 처리 함수의 역할을 넓혀 어떤 특수 연산자든 처리하게 한다.

```anchor evaluateMMorePoly
def divOption : CanFail → Int → Int → Option Int
  | CanFail.div, x, y => if y == 0 then none else pure (x / y)

def divExcept : CanFail → Int → Int → Except String Int
  | CanFail.div, x, y =>
    if y == 0 then
      Except.error s!"Tried to divide {x} by zero"
    else pure (x / y)

def applyPrim [Monad m]
    (applySpecial : special → Int → Int → m Int) :
    Prim special → Int → Int → m Int
  | Prim.plus, x, y => pure (x + y)
  | Prim.minus, x, y => pure (x - y)
  | Prim.times, x, y => pure (x * y)
  | Prim.other op, x, y => applySpecial op x y

def evaluateM [Monad m]
    (applySpecial : special → Int → Int → m Int) :
    Expr (Prim special) → m Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateM applySpecial e1 >>= fun v1 =>
    evaluateM applySpecial e2 >>= fun v2 =>
    applyPrim applySpecial p v1 v2
```

## 효과가 없는 경우
%%%
tag := "monads-arithmetic-example-no-effects"
%%%

{anchorName applyEmpty}`Empty` 타입은 Scala나 Kotlin의 {Kotlin}`Nothing` 타입처럼 생성자가 없으므로 값도 없다. Scala와 Kotlin에서 {Kotlin}`Nothing`은 프로그램을 비정상 종료시키거나 예외를 던지거나 항상 무한 루프에 빠지는 함수처럼 결과를 결코 반환하지 않는 계산을 나타낼 수 있다. 함수나 메서드가 {Kotlin}`Nothing` 타입의 인수를 받는다면 건넬 수 있는 값 자체가 없으므로 그 코드는 실행될 일이 없다. Lean에서는 무한 루프와 예외를 지원하지 않지만, {anchorName applyEmpty}`Empty`는 함수를 호출할 수 없다는 사실을 타입 시스템에 알리는 데 여전히 유용하다. 생성자가 없는 타입의 식 {anchorName nomatch}`E`에 {anchorTerm nomatch}`nomatch E` 구문을 쓰면, 애초에 호출될 수 없으므로 이 자리에서 결과를 반환할 필요도 없다는 사실을 Lean에 알려 준다.

{anchorName PrimCanFail}`Prim`의 매개변수로 {anchorName applyEmpty}`Empty`를 쓰면 {anchorName evaluateMMorePoly}`Prim.plus`, {anchorName evaluateMMorePoly}`Prim.minus`, {anchorName evaluateMMorePoly}`Prim.times` 이외에는 다른 경우가 없다. {anchorName evaluateMMorePoly}`Prim.other` 생성자에 넣을 {anchorName nomatch}`Empty` 타입의 값을 만들 수 없기 때문이다. {anchorName nomatch}`Empty` 타입의 연산자를 정수 두 개에 적용하는 함수는 호출될 일이 없으므로 결과를 반환할 필요도 없다. 따라서 _어떤_ 모나드에서나 사용할 수 있다.

```anchor applyEmpty
def applyEmpty [Monad m] (op : Empty) (_ : Int) (_ : Int) : m Int :=
  nomatch op
```
이 함수를 항등 모나드 {anchorName evalId}`Id`와 함께 쓰면 아무 효과도 없는 식을 평가할 수 있다.
```anchor evalId
open Expr Prim in
#eval evaluateM (m := Id) applyEmpty (prim plus (const 5) (const (-14)))
```
```anchorInfo evalId
-9
```

## 비결정적 탐색
%%%
tag := "nondeterministic-search"
%%%

0으로 나눌 때 그대로 실패하는 대신 앞선 선택으로 되돌아가 다른 입력을 시도해 볼 수도 있다. 알맞은 모나드를 쓰면 같은 {anchorName evalId}`evaluateM`으로 실패하지 않는 답의 _집합_을 비결정적으로 탐색할 수 있다. 그러려면 나눗셈 외에도 결과를 선택하는 방법이 있어야 한다. 한 가지 방법은 식을 쓰는 언어에 {lit}`choose` 함수를 추가하는 것이다. 평가기는 실패하지 않는 결과를 찾는 과정에서 이 함수의 두 인수 중 어느 쪽이든 선택할 수 있다.

이제 평가 결과는 값 하나가 아니라 값의 다중집합이다. 식을 다중집합으로 평가하는 규칙은 다음과 같다.
 * 상수 $`n`의 평가 결과는 원소가 하나인 집합 $`\{n\}`이다.
 * 나눗셈 이외의 산술 연산자는 두 피연산자의 데카르트 곱에 속한 각 쌍에 적용한다. 따라서 $`X + Y`의 평가 결과는 $`\{ x + y \mid x ∈ X, y ∈ Y \}`이다.
 * 나눗셈 $`X / Y`의 평가 결과는 $`\{ x / y \mid x ∈ X, y ∈ Y, y ≠ 0\}`이다. 즉 $`Y`에 들어 있는 $`0`은 모두 제외한다.
 * 선택 연산 $`\mathrm{choose}(x, y)`의 평가 결과는 $`\{ x, y \}`이다.

예를 들어 $`1 + \mathrm{choose}(2, 5)`의 평가 결과는 $`\{ 3, 6 \}`이고, $`1 + 2 / 0`의 평가 결과는 $`\{\}`이며, $`90 / (\mathrm{choose}(-5, 5) + 5)`의 평가 결과는 $`\{ 9 \}`이다. 집합 대신 다중집합을 쓰면 원소가 중복되는지 검사할 필요가 없어 코드가 간단해진다.

:::paragraph
이 비결정적 효과를 나타내는 모나드로는 답이 하나도 없는 경우와 답이 하나 이상 있는 경우를 모두 표현할 수 있어야 한다. 후자의 경우에는 답 하나와 그 뒤에 남은 답들을 함께 나타낸다.

```anchor Many (module := Examples.Monads.Many)
inductive Many (α : Type) where
  | none : Many α
  | more : α → (Unit → Many α) → Many α
```
이 데이터 타입은 {anchorName fromList (module:=Examples.Monads.Many)}`List`와 무척 비슷하다. 차이는 {anchorName etc}`List.cons`가 리스트의 나머지 부분을 저장하는 자리에 {anchorName Many (module:=Examples.Monads.Many)}`more`는 필요할 때 나머지 값을 계산하는 함수를 저장한다는 점이다. 따라서 {anchorName Many (module:=Examples.Monads.Many)}`Many`를 사용하는 쪽에서는 원하는 개수만큼 결과를 찾았을 때 탐색을 멈출 수 있다.
:::

:::paragraph
결과가 하나뿐이라면 {anchorName Many (module:=Examples.Monads.Many)}`more` 생성자에 그 결과와 더는 결과를 내놓지 않는 함수를 넘긴다.

```anchor one (module := Examples.Monads.Many)
def Many.one (x : α) : Many α := Many.more x (fun () => Many.none)
```
:::

:::paragraph
결과를 담은 두 다중집합의 합집합을 구할 때는 먼저 첫 번째 다중집합이 비었는지 확인한다. 비었으면 두 번째 다중집합이 곧 합집합이다. 비어 있지 않으면 첫 번째 다중집합의 첫 원소를 내놓고, 나머지 원소들과 두 번째 다중집합의 합집합을 그 뒤에 잇는다.

```anchor union (module := Examples.Monads.Many)
def Many.union : Many α → Many α → Many α
  | Many.none, ys => ys
  | Many.more x xs, ys => Many.more x (fun () => union (xs ()) ys)
```
:::

:::paragraph
값의 리스트에서 탐색을 시작하면 편리할 때가 있다. {anchorName fromList (module:=Examples.Monads.Many)}`Many.fromList`는 리스트를 결과의 다중집합으로 바꾼다.

```anchor fromList (module := Examples.Monads.Many)
def Many.fromList : List α → Many α
  | [] => Many.none
  | x :: xs => Many.more x (fun () => fromList xs)
```

마찬가지로 탐색을 정의한 뒤 결과에서 원하는 수만큼 값을 꺼내거나 값을 모두 꺼낼 수 있으면 편리하다.

```anchor take (module := Examples.Monads.Many)
def Many.take : Nat → Many α → List α
  | 0, _ => []
  | _ + 1, Many.none => []
  | n + 1, Many.more x xs => x :: (xs ()).take n

def Many.takeAll : Many α → List α
  | Many.none => []
  | Many.more x xs => x :: (xs ()).takeAll
```
:::

{anchorTerm MonadMany (module:=Examples.Monads.Many)}`Monad Many` 인스턴스에는 {anchorName MonadContract}`bind` 연산이 필요하다. 비결정적 탐색에서 두 연산을 차례로 실행한다는 것은 첫 단계의 가능한 결과 각각에 대해 나머지 프로그램을 실행한 뒤 결과를 모두 합친다는 뜻이다. 예를 들어 첫 단계에서 답이 세 개 나오면 세 답에 대해 모두 두 번째 단계를 시도한다. 두 번째 단계에서는 입력마다 답이 몇 개든 나올 수 있으므로, 그 합집합이 전체 탐색 공간을 나타낸다.

```anchor bind (module := Examples.Monads.Many)
def Many.bind : Many α → (α → Many β) → Many β
  | Many.none, _ =>
    Many.none
  | Many.more x xs, f =>
    (f x).union (bind (xs ()) f)
```

{anchorName MonadMany (module:=Examples.Monads.Many)}`Many.one`과 {anchorName MonadMany (module:=Examples.Monads.Many)}`Many.bind`는 모나드 법칙을 만족한다. {anchorTerm bindLeft (module:=Examples.Monads.Many)}`Many.bind (Many.one v) f`가 {anchorTerm bindLeft (module:=Examples.Monads.Many)}`f v`와 같음을 확인하려면 먼저 식을 가능한 데까지 평가해 보자.
```anchorEvalSteps bindLeft (module := Examples.Monads.Many)
Many.bind (Many.one v) f
===>
Many.bind (Many.more v (fun () => Many.none)) f
===>
(f v).union (Many.bind Many.none f)
===>
(f v).union Many.none
```
빈 다중집합은 {anchorName union (module:=Examples.Monads.Many)}`union`의 오른쪽 항등원이므로 이 결과는 {anchorTerm bindLeft (module:=Examples.Monads.Many)}`f v`와 동등하다. {anchorTerm bindOne (module:=Examples.Monads.Many)}`Many.bind v Many.one`가 {anchorName bindOne (module:=Examples.Monads.Many)}`v`와 같음을 확인하려면 {anchorName bindOne (module:=Examples.Monads.Many)}`Many.bind`가 {anchorName bindOne (module:=Examples.Monads.Many)}`v`의 각 원소에 {anchorName one (module:=Examples.Monads.Many)}`Many.one`을 적용해 얻은 결과를 모두 합친다는 점을 생각해 보자. 즉 {anchorName bindOne (module:=Examples.Monads.Many)}`v`가 {anchorTerm vSet (module:=Examples.Monads.Many)}`{v₁, v₂, v₃, …, vₙ}` 꼴이면 {anchorTerm bindOne (module:=Examples.Monads.Many)}`Many.bind v Many.one`은 {anchorTerm vSets (module:=Examples.Monads.Many)}`{v₁} ∪ {v₂} ∪ {v₃} ∪ … ∪ {vₙ}`이고, 이는 곧 {anchorTerm vSet (module:=Examples.Monads.Many)}`{v₁, v₂, v₃, …, vₙ}`이다.

마지막으로 {anchorName bind (module:=Examples.Monads.Many)}`Many.bind`가 결합법칙을 만족하는지 확인하려면 {anchorTerm bindBindLeft (module:=Examples.Monads.Many)}`Many.bind (Many.bind v f) g`가 {anchorTerm bindBindRight (module:=Examples.Monads.Many)}`Many.bind v (fun x => Many.bind (f x) g)`와 같음을 보이면 된다. {anchorName bindBindRight (module:=Examples.Monads.Many)}`v`가 {anchorTerm vSet (module:=Examples.Monads.Many)}`{v₁, v₂, v₃, …, vₙ}` 꼴이라고 하면 다음과 같다.
```anchorEvalSteps bindUnion (module := Examples.Monads.Many)
Many.bind v f
===>
f v₁ ∪ f v₂ ∪ f v₃ ∪ … ∪ f vₙ
```
따라서 왼쪽 식을 풀어 쓰면 다음과 같다.
```anchorEvalSteps bindBindLeft (module := Examples.Monads.Many)
Many.bind (Many.bind v f) g
===>
Many.bind (f v₁) g ∪
Many.bind (f v₂) g ∪
Many.bind (f v₃) g ∪
… ∪
Many.bind (f vₙ) g
```
마찬가지로 오른쪽 식을 풀어 보자.
```anchorEvalSteps bindBindRight (module := Examples.Monads.Many)
Many.bind v (fun x => Many.bind (f x) g)
===>
(fun x => Many.bind (f x) g) v₁ ∪
(fun x => Many.bind (f x) g) v₂ ∪
(fun x => Many.bind (f x) g) v₃ ∪
… ∪
(fun x => Many.bind (f x) g) vₙ
===>
Many.bind (f v₁) g ∪
Many.bind (f v₂) g ∪
Many.bind (f v₃) g ∪
… ∪
Many.bind (f vₙ) g
```
양변이 같으므로 {anchorName bindAssoc (module:=Examples.Monads.Many)}`Many.bind`는 결합법칙을 만족한다.

이렇게 얻은 모나드 인스턴스는 다음과 같다.

```anchor MonadMany (module := Examples.Monads.Many)
instance : Monad Many where
  pure := Many.one
  bind := Many.bind
```
이 모나드를 쓰는 탐색의 예로, 리스트에 있는 수로 만들 수 있는 조합 중 합이 15인 것을 모두 찾아보자.

```anchor addsTo (module := Examples.Monads.Many)
def addsTo (goal : Nat) : List Nat → Many (List Nat)
  | [] =>
    if goal == 0 then
      pure []
    else
      Many.none
  | x :: xs =>
    if x > goal then
      addsTo goal xs
    else
      (addsTo goal xs).union
        (addsTo (goal - x) xs >>= fun answer =>
         pure (x :: answer))
```
탐색은 리스트를 따라 재귀적으로 진행한다. 빈 리스트에서는 목표 합이 {anchorTerm addsTo (module:=Examples.Monads.Many)}`0`일 때만 탐색에 성공한다. 리스트가 비어 있지 않을 때는 두 경우가 있다. 첫 원소가 목표 합보다 크면 이 원소를 포함하는 해는 없고, 그렇지 않으면 해에 포함될 수 있다. 첫 원소가 후보가 _아니면_ 리스트의 꼬리에서 탐색을 계속한다. 후보라면 첫 원소를 포함하지 않는 해와 포함하는 해를 {anchorName union (module:=Examples.Monads.Many)}`Many.union`으로 합친다. 전자는 꼬리에 대한 재귀 호출로 구한다. 후자는 목표 합에서 첫 원소를 뺀 뒤 꼬리를 재귀적으로 탐색하고, 그렇게 구한 각 해의 앞에 첫 원소를 붙인다.

보조 함수 {anchorName printList (module:=Examples.Monads.Many)}`printList`는 결과를 한 줄에 하나씩 출력한다.

```anchor printList (module := Examples.Monads.Many)
def printList [ToString α] : List α → IO Unit
  | [] => pure ()
  | x :: xs => do
    IO.println x
    printList xs
```
```anchor addsToFifteen (module := Examples.Monads.Many)
#eval printList (addsTo 15 [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]).takeAll
```
```anchorInfo addsToFifteen (module := Examples.Monads.Many)
[7, 8]
[6, 9]
[5, 10]
[4, 5, 6]
[3, 5, 7]
[3, 4, 8]
[2, 6, 7]
[2, 5, 8]
[2, 4, 9]
[2, 3, 10]
[2, 3, 4, 6]
[1, 6, 8]
[1, 5, 9]
[1, 4, 10]
[1, 3, 5, 6]
[1, 3, 4, 7]
[1, 2, 5, 7]
[1, 2, 4, 8]
[1, 2, 3, 9]
[1, 2, 3, 4, 5]
```

:::paragraph
다중집합을 결과로 내는 산술식 평가기로 돌아가 보자. {anchorName NeedsSearch}`choose` 연산자로 값을 비결정적으로 선택할 수 있다. 그 선택으로 0으로 나누게 되면 해당 선택은 무효가 된다.

```anchor NeedsSearch
inductive NeedsSearch
  | div
  | choose

def applySearch : NeedsSearch → Int → Int → Many Int
  | NeedsSearch.choose, x, y =>
    Many.fromList [x, y]
  | NeedsSearch.div, x, y =>
    if y == 0 then
      Many.none
    else Many.one (x / y)
```
:::

:::paragraph
이 연산자들로 앞서 본 예를 평가하면 다음과 같다.

```anchor opening
open Expr Prim NeedsSearch
```
```anchor searchA
#eval
  (evaluateM applySearch
    (prim plus (const 1)
      (prim (other choose) (const 2)
        (const 5)))).takeAll
```
```anchorInfo searchA
[3, 6]
```
```anchor searchB
#eval
  (evaluateM applySearch
    (prim plus (const 1)
      (prim (other div) (const 2)
        (const 0)))).takeAll
```
```anchorInfo searchB
[]
```
```anchor searchC
#eval
  (evaluateM applySearch
    (prim (other div) (const 90)
      (prim plus (prim (other choose) (const (-5)) (const 5))
        (const 5)))).takeAll
```
```anchorInfo searchC
[9]
```
:::

## 사용자 정의 환경
%%%
tag := "custom-environments"
%%%

문자열을 연산자로 쓸 수 있게 하고 각 문자열에 그 연산을 구현하는 함수를 대응시키면 사용자가 직접 평가기를 확장할 수 있다. 예를 들어 나머지를 구하는 연산자나 두 인수 중 큰 값을 반환하는 연산자를 추가할 수 있다. 함수 이름과 그 구현 사이의 대응을 _환경_이라고 한다.

재귀 호출을 할 때마다 환경을 전달해야 한다. 언뜻 보면 {anchorName evaluateM}`evaluateM`에 환경을 담을 인수를 하나 추가하고 재귀 호출마다 이 인수를 전달해야 할 듯하다. 하지만 이렇게 인수를 전달하는 일도 모나드의 한 형태다. 알맞은 {anchorName evaluateM}`Monad` 인스턴스만 있으면 평가기를 그대로 쓸 수 있다.

함수를 모나드로 쓰는 방식을 흔히 _리더 모나드_라고 한다. 리더 모나드에서 식을 평가하는 규칙은 다음과 같다.
 * 상수 $`n`은 상수 함수 $`λ e . n`으로 평가한다.
 * 산술 연산자는 인수를 각 피연산자에 전달하는 함수로 평가한다. 따라서 $`f + g`의 평가 결과는 $`λ e . f(e) + g(e)`이다.
 * 사용자 정의 연산자는 해당 연산을 인수에 적용한 결과를 돌려준다. 따라서 $`f \ \mathrm{OP}\ g`의 평가 결과는 다음 함수다.
   $$`
     λ e .
     \begin{cases}
     h(f(e), g(e)) & \mathrm{if}\ e\ \mathrm{contains}\ (\mathrm{OP}, h) \\
     0 & \mathrm{otherwise}
     \end{cases}
   `
   알 수 없는 연산자를 적용했을 때는 기본값으로 $`0`을 쓴다.

:::paragraph
Lean에서 리더 모나드를 정의하려면 먼저 {anchorName Reader}`Reader` 타입과 환경을 읽는 효과를 정의한다.

```anchor Reader
def Reader (ρ : Type) (α : Type) : Type := ρ → α

def read : Reader ρ ρ := fun env => env
```
관례상 환경에는 ‘로’라고 읽는 그리스 문자 {anchorName Reader}`ρ`를 쓴다.
:::

:::paragraph
산술식의 상수를 상수 함수로 평가한다는 점에서 {anchorName Reader}`Reader`의 {anchorName IdMonad}`pure`도 상수 함수를 반환하도록 정의하면 알맞다.

```anchor ReaderPure
def Reader.pure (x : α) : Reader ρ α := fun _ => x
```
:::


반면 {anchorName MonadContract}`bind`의 정의는 조금 까다롭다. 타입은 {anchorTerm readerBindType}`Reader ρ α → (α → Reader ρ β) → Reader ρ β`이다. {anchorName Reader}`Reader`의 정의를 펼쳐 {anchorTerm readerBindTypeEval}`(ρ → α) → (α → ρ → β) → (ρ → β)`로 쓰면 이해하기가 조금 더 쉽다. 첫 번째 인수는 환경을 받는 함수다. 두 번째 인수는 그 함수의 결과를 받아, 다시 환경을 받는 함수로 바꾼다. 이 둘을 조합한 결과도 환경을 기다리는 함수다.

이 함수를 작성할 때는 Lean과 대화하듯 도움을 받을 수 있다. 먼저 인수와 반환 타입을 최대한 명시해 Lean에 단서를 충분히 주고 정의의 본문은 밑줄로 남겨 두자.
```anchor readerbind0
def Reader.bind {ρ : Type} {α : Type} {β : Type}
  (result : ρ → α) (next : α → ρ → β) : ρ → β :=
  _
```
Lean은 현재 범위에서 쓸 수 있는 변수와 결과에 기대하는 타입을 메시지로 보여 준다. {lit}`⊢`는 지하철 개찰구를 닮아서 {termAnchor "--tech-term-turnstile"}[]{deftech (key := "turnstile")}[*턴스타일*](turnstile)이라고 부른다. 이 기호 왼쪽에는 지역 변수가, 오른쪽에는 구하려는 타입이 나온다. 이 메시지에서 그 타입은 {anchorTerm readerbind0}`ρ → β`이다.
```anchorError readerbind0
don't know how to synthesize placeholder
context:
ρ α β : Type
result : ρ → α
next : α → ρ → β
⊢ ρ → β
```

반환 타입이 함수이므로 먼저 {kw}`fun`으로 밑줄을 감싸 보자.
```anchor readerbind1
def Reader.bind {ρ : Type} {α : Type} {β : Type}
  (result : ρ → α) (next : α → ρ → β) : ρ → β :=
  fun env => _
```
이제 메시지에 함수의 인수가 지역 변수로 나타난다.
```anchorError readerbind1
don't know how to synthesize placeholder
context:
ρ α β : Type
result : ρ → α
next : α → ρ → β
env : ρ
⊢ β
```

현재 문맥에서 {anchorName readerbind2a}`β` 타입의 값을 만들 수 있는 것은 {anchorName readerbind2a}`next`뿐이고, 그러려면 인수 두 개가 필요하다. 두 인수도 각각 밑줄로 남길 수 있다.
```anchor readerbind2a
def Reader.bind {ρ : Type} {α : Type} {β : Type}
  (result : ρ → α) (next : α → ρ → β) : ρ → β :=
  fun env => next _ _
```
두 밑줄에는 차례대로 다음 메시지가 표시된다.
```anchorError readerbind2a
don't know how to synthesize placeholder
context:
ρ α β : Type
result : ρ → α
next : α → ρ → β
env : ρ
⊢ α
```
```anchorError readerbind2b
don't know how to synthesize placeholder
context:
ρ α β : Type
result : ρ → α
next : α → ρ → β
env : ρ
⊢ ρ
```

:::paragraph
첫 번째 밑줄부터 채워 보자. 현재 문맥에서 {anchorName readerbind3}`α` 타입의 값을 만들 수 있는 것은 {anchorName readerbind3}`result`뿐이다.
```anchor readerbind3
def Reader.bind {ρ : Type} {α : Type} {β : Type}
  (result : ρ → α) (next : α → ρ → β) : ρ → β :=
  fun env => next (result _) _
```
이제 두 밑줄에 같은 오류 메시지가 나온다.
```anchorError readerbind3
don't know how to synthesize placeholder
context:
ρ α β : Type
result : ρ → α
next : α → ρ → β
env : ρ
⊢ ρ
```
:::

:::paragraph
다행히 두 밑줄을 모두 {anchorName readerbind4}`env`로 바꾸면 된다.

```anchor readerbind4
def Reader.bind {ρ : Type} {α : Type} {β : Type}
  (result : ρ → α) (next : α → ρ → β) : ρ → β :=
  fun env => next (result env) env
```
:::

마지막으로 펼쳐 쓴 {anchorName Readerbind}`Reader`를 다시 원래 이름으로 쓰고, 굳이 명시할 필요가 없는 부분을 정리하면 다음과 같다.

```anchor Readerbind
def Reader.bind
    (result : Reader ρ α)
    (next : α → Reader ρ β) : Reader ρ β :=
  fun env => next (result env) env
```

‘타입을 따라가는’ 것만으로 언제나 올바른 함수를 쓸 수 있는 것은 아니다. 완성한 프로그램을 정작 이해하지 못할 위험도 있다. 하지만 아직 쓰지 않은 프로그램보다 이미 작성한 프로그램을 이해하는 편이 쉬울 때도 있고, 밑줄을 채워 가면서 작동 원리를 깨닫기도 한다. 이 예에서 {anchorName Readerbind}`Reader.bind`는 {anchorName IdMonad}`Id`의 {anchorName IdMonad}`bind`와 거의 똑같이 동작한다. 인수를 하나 더 받아 자신의 인수들에 넘긴다는 차이만 떠올리면 동작을 이해하기 쉽다.

상수 함수를 만드는 {anchorName ReaderPure}`Reader.pure`와 {anchorName Readerbind}`Reader.bind`는 모나드 법칙을 만족한다. {anchorTerm ReaderMonad1}`Reader.bind (Reader.pure v) f`가 {anchorTerm ReaderMonad1}`f v`와 같음을 확인하려면 마지막 단계까지 정의를 차례로 대입하면 된다.
```anchorEvalSteps ReaderMonad1
Reader.bind (Reader.pure v) f
===>
fun env => f ((Reader.pure v) env) env
===>
fun env => f ((fun _ => v) env) env
===>
fun env => f v env
===>
f v
```
모든 함수 {anchorName eta}`f`에 대해 {anchorTerm eta}`fun x => f x`는 {anchorName eta}`f`와 같으므로 첫 번째 법칙이 성립한다. {anchorTerm ReaderMonad2}`Reader.bind r Reader.pure`가 {anchorName ReaderMonad2}`r`와 같다는 것도 비슷한 방법으로 확인할 수 있다.
```anchorEvalSteps ReaderMonad2
Reader.bind r Reader.pure
===>
fun env => Reader.pure (r env) env
===>
fun env => (fun _ => (r env)) env
===>
fun env => r env
```
리더 작업 {anchorName ReaderMonad2}`r` 자체가 함수이므로 이 결과는 {anchorName ReaderMonad2}`r`와 같다. 결합법칙을 확인하려면 {anchorEvalStep ReaderMonad3a 0}`Reader.bind (Reader.bind r f) g`와 {anchorEvalStep ReaderMonad3b 0}`Reader.bind r (fun x => Reader.bind (f x) g)`에도 같은 방법을 적용하면 된다.
```anchorEvalSteps ReaderMonad3a
Reader.bind (Reader.bind r f) g
===>
fun env => g ((Reader.bind r f) env) env
===>
fun env => g ((fun env' => f (r env') env') env) env
===>
fun env => g (f (r env) env) env
```

{anchorEvalStep ReaderMonad3b 0}`Reader.bind r (fun x => Reader.bind (f x) g)`도 같은 식으로 축약된다.
```anchorEvalSteps ReaderMonad3b
Reader.bind r (fun x => Reader.bind (f x) g)
===>
Reader.bind r (fun x => fun env => g (f x env) env)
===>
fun env => (fun x => fun env' => g (f x env') env') (r env) env
===>
fun env => (fun env' => g (f (r env) env') env') env
===>
fun env => g (f (r env) env) env
```

따라서 다음과 같이 {anchorTerm MonadReaderInst}`Monad (Reader ρ)` 인스턴스를 정의할 수 있다.

```anchor MonadReaderInst
instance : Monad (Reader ρ) where
  pure x := fun _ => x
  bind x f := fun env => f (x env) env
```

식 평가기에 전달할 사용자 정의 환경은 쌍의 리스트로 나타낼 수 있다.

```anchor Env
abbrev Env : Type := List (String × (Int → Int → Int))
```
예를 들어 {anchorName exampleEnv}`exampleEnv`에는 최댓값을 구하는 함수와 나머지를 구하는 함수가 들어 있다.

```anchor exampleEnv
def exampleEnv : Env := [("max", max), ("mod", (· % ·))]
```

Lean에는 쌍의 리스트에서 키에 대응하는 값을 찾는 {anchorName etc}`List.lookup`가 이미 있다. 따라서 {anchorName applyPrimReader}`applyPrimReader`에서는 환경에 사용자 정의 함수가 있는지만 확인하면 된다. 모르는 함수라면 {anchorTerm applyPrimReader}`0`을 반환한다.

```anchor applyPrimReader
def applyPrimReader (op : String) (x : Int) (y : Int) : Reader Env Int :=
  read >>= fun env =>
  match env.lookup op with
  | none => pure 0
  | some f => pure (f x y)
```

{anchorName readerEval}`evaluateM`에 {anchorName readerEval}`applyPrimReader`와 식을 넘기면 환경을 기다리는 함수가 나온다. 마침 쓸 수 있는 환경 {anchorName readerEval}`exampleEnv`가 있다.
```anchor readerEval
open Expr Prim in
#eval
  evaluateM applyPrimReader
    (prim (other "max") (prim plus (const 5) (const 4))
      (prim times (const 3)
        (const 2)))
    exampleEnv
```
```anchorInfo readerEval
9
```

{anchorName Many (module:=Examples.Monads.Many)}`Many`와 마찬가지로 {anchorName Reader}`Reader`도 대부분의 언어에서 표현하기 어려운 효과지만 타입 클래스와 모나드 덕분에 다른 효과만큼 편리하게 쓸 수 있다. Common Lisp, Clojure, Emacs Lisp의 동적 변수 또는 특수 변수도 {anchorName Reader}`Reader`처럼 쓸 수 있다. 마찬가지로 Scheme과 Racket의 매개변수 객체는 {anchorName Reader}`Reader`에 정확히 대응하는 효과다. Kotlin에서 흔히 쓰는 문맥 객체로도 비슷한 문제를 풀 수 있다. 다만 문맥 객체는 기본적으로 함수 인수를 자동으로 전달하는 수단이므로, 언어에 내장된 효과보다는 리더 모나드로 효과를 표현하는 방식에 더 가깝다.

## 연습문제
%%%
tag := "monads-arithmetic-example-exercises"
%%%

### 모나드 법칙 확인하기
%%%
tag := "Functional-Programming-in-Lean--Monads--Example___-Arithmetic-in-Monads--Further-Effects--Exercises--Checking-Contracts"
%%%

{anchorTerm StateMonad}`State σ`와 {anchorTerm MonadOptionExcept}`Except ε`가 모나드 법칙을 만족하는지 확인하라.


### 실패할 수 있는 리더
%%%
tag := "Functional-Programming-in-Lean--Monads--Example___-Arithmetic-in-Monads--Further-Effects--Exercises--Readers-with-Failure"
%%%
사용자 정의 연산자가 정의되어 있지 않으면 0을 반환하던 리더 모나드 예제를 고쳐 실패를 나타낼 수 있게 하라. 다음 정의를 사용하라.

```anchor ReaderFail
def ReaderOption (ρ : Type) (α : Type) : Type := ρ → Option α

def ReaderExcept (ε : Type) (ρ : Type) (α : Type) : Type := ρ → Except ε α
```
다음 과제를 수행하라.
 1. 알맞은 {lit}`pure`와 {lit}`bind` 함수를 작성하라.
 2. 두 함수가 {anchorName evaluateM}`Monad` 법칙을 만족하는지 확인하라.
 3. {anchorName ReaderFail}`ReaderOption`과 {anchorName ReaderFail}`ReaderExcept`의 {anchorName evaluateM}`Monad` 인스턴스를 작성하라.
 4. 알맞은 {anchorName evaluateM}`applyPrim` 연산자를 정의하고 몇 가지 예시 식에 {anchorName evaluateM}`evaluateM`을 적용해 시험하라.

### 계산을 추적하는 평가기
%%%
tag := "monads-arithmetic-example-exercise-trace"
%%%

평가기에 {anchorName MonadWriter}`WithLog` 타입을 사용하면 원하는 연산을 골라 추적할 수 있다. 구체적으로 다음 {anchorName ToTrace}`ToTrace` 타입으로 어느 연산자를 추적할지 표시할 수 있다.

```anchor ToTrace
inductive ToTrace (α : Type) : Type where
  | trace : α → ToTrace α
```
추적 기능이 있는 평가기에서는 식의 타입이 {anchorTerm ToTraceExpr}`Expr (Prim (ToTrace (Prim Empty)))`이어야 한다. 이 타입에서 식에 쓸 수 있는 연산자는 덧셈, 뺄셈, 곱셈과 각각의 추적 버전이다. 가장 안쪽 인수 {anchorName ToTraceExpr}`Empty`는 {anchorName ToTrace}`trace` 안에 기본 연산자 세 개 이외의 특수 연산자가 없음을 나타낸다.

다음 과제를 수행하라.
 1. {anchorTerm MonadWriter}`Monad (WithLog logged)` 인스턴스를 구현하라.
 2. 추적할 연산자를 인수에 적용하면서 연산자와 인수를 모두 로그에 남기는 함수 {anchorName applyTracedType}`applyTraced`를 작성하라. 타입은 {anchorTerm applyTracedType}`ToTrace (Prim Empty) → Int → Int → WithLog (Prim Empty × Int × Int) Int`이다.

올바르게 구현했다면 다음 식을 평가했을 때
```anchor evalTraced
open Expr Prim ToTrace in
#eval
  evaluateM applyTraced
    (prim (other (trace times))
      (prim (other (trace plus)) (const 1)
        (const 2))
      (prim (other (trace minus)) (const 3)
        (const 4)))
```
다음 결과가 나와야 한다.
```anchorInfo evalTraced
{ log := [(Prim.plus, 1, 2), (Prim.minus, 3, 4), (Prim.times, 3, -1)], val := -3 }
```

힌트: 결과 로그에는 {anchorTerm ToTraceExpr}`Prim Empty` 타입의 값이 들어간다. 이 값을 {kw}`#eval`의 결과로 표시하려면 다음 인스턴스가 필요하다.

```anchor ReprInstances
deriving instance Repr for WithLog
deriving instance Repr for Empty
deriving instance Repr for Prim
```
