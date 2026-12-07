module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads.Do"

#doc (Manual) "모나드의 {kw}`do` 표기법" =>
%%%
file := "do--Notation-for-Monads"
tag := "monad-do-notation"
%%%

모나드에 기반한 API는 강력하지만 익명 함수와 {lit}`>>=`를 일일이 쓰면 코드가 다소 번잡하다. {anchorName names}`HAdd.hAdd`를 직접 호출하는 대신 중위 연산자를 쓰듯이, Lean에는 모나드를 쓰는 프로그램을 쉽게 읽고 작성할 수 있는 _{kw}`do` 표기법_이 있다. {anchorName names}`IO` 프로그램을 작성할 때 썼던 바로 그 {kw}`do` 표기법이다. {anchorName names}`IO`도 모나드이기 때문이다.

{ref "hello-world"}[안녕, 세상아!]에서는 {kw}`do` 구문으로 {anchorName names}`IO` 작업을 조합하고 그 프로그램의 의미를 직접 설명했다. 이제 모나드로 프로그래밍하는 법을 알았으니 {kw}`do`가 어떤 모나드 연산으로 변환되는지 살펴보자.

{kw}`do`의 첫 번째 변환 규칙은 {kw}`do` 안의 문장이 식 {anchorName doSugar1a}`E` 하나뿐일 때 적용한다. 이때는 {kw}`do`를 지운다. 예를 들어 다음 코드는
```anchor doSugar1a
do E
```
아래와 같이 바뀐다.
```anchor doSugar1b
E
```

두 번째 규칙은 {kw}`do`의 첫 문장이 화살표를 써서 지역 변수를 바인딩하는 {kw}`let`일 때 적용한다. {lit}`>>=`와 같은 변수를 바인딩하는 함수를 써서 바꾼다. 예를 들어 다음 코드는
```anchor doSugar2a
 do let x ← E₁
    Stmt
    …
    Eₙ
```
아래와 같이 바뀐다.
```anchor doSugar2b
E₁ >>= fun x =>
  do Stmt
     …
     Eₙ
```

{kw}`do` 블록의 첫 문장이 식이면 {anchorName names}`Unit`을 반환하는 모나드 작업으로 간주한다. 따라서 함수는 {anchorName names}`Unit`의 생성자에 패턴 매칭한다. 예를 들어 다음 코드는
```anchor doSugar3a
  do E₁
     Stmt
     …
     Eₙ
```
아래와 같이 바뀐다.
```anchor doSugar3b
E₁ >>= fun () =>
  do Stmt
     …
     Eₙ
```

마지막으로 {kw}`do` 블록의 첫 문장이 {lit}`:=`를 쓰는 {kw}`let`이면 보통의 let 식으로 바꾼다. 예를 들어 다음 코드는
```anchor doSugar4a
do let x := E₁
   Stmt
   …
   Eₙ
```
아래와 같이 바뀐다.
```anchor doSugar4b
let x := E₁
do Stmt
   …
   Eₙ
```

:::paragraph
{anchorName firstThirdFifthSeventhMonad (module := Examples.Monads.Class)}`Monad` 클래스로 작성한 {anchorName firstThirdFifthSeventhMonad (module := Examples.Monads.Class)}`firstThirdFifthSeventh`의 정의는 다음과 같다.

```anchor firstThirdFifthSeventhMonad (module := Examples.Monads.Class)
def firstThirdFifthSeventh [Monad m] (lookup : List α → Nat → m α)
    (xs : List α) : m (α × α × α × α) :=
  lookup xs 0 >>= fun first =>
  lookup xs 2 >>= fun third =>
  lookup xs 4 >>= fun fifth =>
  lookup xs 6 >>= fun seventh =>
  pure (first, third, fifth, seventh)
```
{kw}`do` 표기법으로 쓰면 훨씬 읽기 쉽다.
```anchor firstThirdFifthSeventhDo
def firstThirdFifthSeventh [Monad m] (lookup : List α → Nat → m α)
    (xs : List α) : m (α × α × α × α) := do
  let first ← lookup xs 0
  let third ← lookup xs 2
  let fifth ← lookup xs 4
  let seventh ← lookup xs 6
  pure (first, third, fifth, seventh)
```
:::

:::paragraph
{anchorName mapM}`Monad` 타입 클래스 없이 트리의 노드에 번호를 매기는 함수 {anchorName numberMonadicish (module := Examples.Monads)}`number`를 다음과 같이 작성했다.

```anchor numberMonadicish (module := Examples.Monads)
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
{anchorName mapM}`Monad`와 {kw}`do`를 쓰면 정의가 한결 간결해진다.

```anchor numberDo
def number (t : BinTree α) : BinTree (Nat × α) :=
  let rec helper : BinTree α → State Nat (BinTree (Nat × α))
    | BinTree.leaf => pure BinTree.leaf
    | BinTree.branch left x right => do
      let numberedLeft ← helper left
      let n ← get
      set (n + 1)
      let numberedRight ← helper right
      ok (BinTree.branch numberedLeft (n, x) numberedRight)
  (helper t 0).snd
```
:::

{anchorName names}`IO`에서 썼던 {kw}`do`의 편의 기능은 다른 모나드에서도 모두 쓸 수 있다. 예를 들어 중첩 작업은 어느 모나드에서나 쓸 수 있다. 앞에서 본 {anchorName mapM (module:=Examples.Monads.Class)}`mapM`의 정의는 다음과 같다.

```anchor mapM (module := Examples.Monads.Class)
def mapM [Monad m] (f : α → m β) : List α → m (List β)
  | [] => pure []
  | x :: xs =>
    f x >>= fun hd =>
    mapM f xs >>= fun tl =>
    pure (hd :: tl)
```
{kw}`do` 표기법으로 쓰면 다음과 같다.

```anchor mapM
def mapM [Monad m] (f : α → m β) : List α → m (List β)
  | [] => pure []
  | x :: xs => do
    let hd ← f x
    let tl ← mapM f xs
    pure (hd :: tl)
```
중첩 작업을 쓰면 모나드를 쓰지 않는 원래의 {anchorName names}`map`만큼이나 짧아진다.

```anchor mapMNested
def mapM [Monad m] (f : α → m β) : List α → m (List β)
  | [] => pure []
  | x :: xs => do
    pure ((← f x) :: (← mapM f xs))
```
중첩 작업으로 {anchorName numberDoShort}`number`도 훨씬 간결하게 쓸 수 있다.

```anchor numberDoShort
def increment : State Nat Nat := do
  let n ← get
  set (n + 1)
  pure n

def number (t : BinTree α) : BinTree (Nat × α) :=
  let rec helper : BinTree α → State Nat (BinTree (Nat × α))
    | BinTree.leaf => pure BinTree.leaf
    | BinTree.branch left x right => do
      pure
        (BinTree.branch
          (← helper left)
          ((← increment), x)
          (← helper right))
  (helper t 0).snd
```



# 연습문제
%%%
tag := "monad-do-notation-exercises"
%%%

 * {anchorName evaluateM (module:=Examples.Monads.Class)}`evaluateM`과 그 보조 함수, 그리고 각각의 구체적인 사용 예를 {lit}`>>=`의 명시적 호출에서 {kw}`do` 표기법으로 바꾸어 작성하라.
 * 중첩 작업을 써서 {anchorName firstThirdFifthSeventhDo}`firstThirdFifthSeventh`을 다시 작성하라.
