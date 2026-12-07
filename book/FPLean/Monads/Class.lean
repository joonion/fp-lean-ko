module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads.Class"

#doc (Manual) "모나드 타입 클래스" =>
%%%
file := "The-Monad-Type-Class"
tag := "monad-type-class"
%%%

:::paragraph
Lean 표준 라이브러리에는 {lit}`ok`나 {lit}`andThen` 같은 연산을 오버로딩하는 타입 클래스가 있다. 모나드인 타입마다 연산을 따로 가져올 필요 없이 _어떤_ 모나드에서나 같은 연산을 쓸 수 있다. 모나드에는 앞에서 본 {lit}`ok`와 {lit}`andThen`에 해당하는 두 연산이 있다.

```anchor FakeMonad
class Monad (m : Type → Type) where
  pure : α → m α
  bind : m α → (α → m β) → m β
```
이 정의는 조금 단순화한 것이다. Lean 라이브러리에서 실제로 쓰는 정의는 이보다 복잡하며 뒤에서 살펴본다.
:::

:::paragraph
{anchorName MonadOptionExcept}`Option`과 {anchorTerm MonadOptionExcept}`Except ε`의 {anchorName MonadOptionExcept}`Monad` 인스턴스는 앞에서 각 타입에 맞게 작성한 {lit}`andThen`의 정의를 응용해 만들 수 있다.

```anchor MonadOptionExcept
instance : Monad Option where
  pure x := some x
  bind opt next :=
    match opt with
    | none => none
    | some x => next x

instance : Monad (Except ε) where
  pure x := Except.ok x
  bind attempt next :=
    match attempt with
    | Except.error e => Except.error e
    | Except.ok x => next x
```
:::

:::paragraph
예를 들어 앞에서는 {lit}`firstThirdFifthSeventh`을 반환 타입 {anchorTerm Names}`Option α`와 {anchorTerm Names}`Except String α`에 맞게 따로 정의했다. 이제는 _어떤_ 모나드에서나 쓸 수 있도록 다형 함수로 정의할 수 있다. 다만 원소를 찾지 못했을 때의 동작은 모나드에 따라 다를 수 있으므로 조회 함수를 인수로 받아야 한다. {anchorName FakeMonad}`bind`의 중위 표기는 {lit}`>>=`이다. 앞의 예에서 쓴 {lit}`~~>`와 역할이 같다.

```anchor firstThirdFifthSeventhMonad
def firstThirdFifthSeventh [Monad m] (lookup : List α → Nat → m α)
    (xs : List α) : m (α × α × α × α) :=
  lookup xs 0 >>= fun first =>
  lookup xs 2 >>= fun third =>
  lookup xs 4 >>= fun fifth =>
  lookup xs 6 >>= fun seventh =>
  pure (first, third, fifth, seventh)
```
:::

:::paragraph
느린 포유류와 빠른 새의 예시 리스트를 가지고, 방금 구현한 {anchorName firstThirdFifthSeventhMonad}`firstThirdFifthSeventh`을 {moduleName}`Option`과 함께 써 보자.

```anchor animals
def slowMammals : List String :=
  ["Three-toed sloth", "Slow loris"]

def fastBirds : List String := [
  "Peregrine falcon",
  "Saker falcon",
  "Golden eagle",
  "Gray-headed albatross",
  "Spur-winged goose",
  "Swift",
  "Anna's hummingbird"
]
```
```anchor noneSlow
#eval firstThirdFifthSeventh (fun xs i => xs[i]?) slowMammals
```
```anchorInfo noneSlow
none
```
```anchor someFast
#eval firstThirdFifthSeventh (fun xs i => xs[i]?) fastBirds
```
```anchorInfo someFast
some ("Peregrine falcon", "Golden eagle", "Spur-winged goose", "Anna's hummingbird")
```
:::

:::paragraph
{anchorName getOrExcept}`Except`의 조회 함수 {lit}`get`에 쓰임새가 더 잘 드러나는 이름을 붙이면, 같은 {anchorName firstThirdFifthSeventhMonad}`firstThirdFifthSeventh` 구현을 {anchorName getOrExcept}`Except`에도 그대로 쓸 수 있다.

```anchor getOrExcept
def getOrExcept (xs : List α) (i : Nat) : Except String α :=
  match xs[i]? with
  | none =>
    Except.error s!"Index {i} not found (maximum is {xs.length - 1})"
  | some x =>
    Except.ok x
```
```anchor errorSlow
#eval firstThirdFifthSeventh getOrExcept slowMammals
```
```anchorInfo errorSlow
Except.error "Index 2 not found (maximum is 1)"
```
```anchor okFast
#eval firstThirdFifthSeventh getOrExcept fastBirds
```
```anchorInfo okFast
Except.ok ("Peregrine falcon", "Golden eagle", "Spur-winged goose", "Anna's hummingbird")
```
{anchorName firstThirdFifthSeventhMonad}`m`에 {anchorName firstThirdFifthSeventhMonad}`Monad` 인스턴스가 있어야 한다는 조건 덕분에 {lit}`>>=`와 {anchorName firstThirdFifthSeventhMonad}`pure` 연산을 쓸 수 있다.
:::

# 여러 모나드에 공통으로 쓰는 연산
%%%
tag := "monad-class-polymorphism"
%%%

:::paragraph
여러 타입이 모나드이므로 _어떤_ 모나드에나 적용할 수 있는 다형 함수는 쓰임새가 넓다. 예를 들어 {anchorName mapM}`mapM`은 {anchorName Names (show:=map)}`Functor.map`의 변형이다. {anchorName mapM}`Monad`를 이용해 함수를 차례로 적용하고 그 결과를 모은다.

```anchor mapM
def mapM [Monad m] (f : α → m β) : List α → m (List β)
  | [] => pure []
  | x :: xs =>
    f x >>= fun hd =>
    mapM f xs >>= fun tl =>
    pure (hd :: tl)
```
함수 인수 {anchorName mapM}`f`의 반환 타입에 따라 어느 {anchorName mapM}`Monad` 인스턴스를 쓸지가 정해진다. 따라서 {anchorName mapM}`mapM`에는 로그를 남기는 함수도, 실패할 수 있는 함수도, 변경 가능한 상태를 쓰는 함수도 전달할 수 있다. {anchorName mapM}`f`의 타입이 사용할 수 있는 효과를 결정하므로 API 설계자는 허용할 효과를 엄밀하게 제한할 수 있다.
:::

:::paragraph
{ref "numbering-tree-nodes"}[이 장의 도입부]에서 살펴본 {anchorTerm StateEx}`State σ α`는 {anchorName StateEx}`σ` 타입의 가변 변수를 쓰고 {anchorName StateEx}`α` 타입의 값을 반환하는 프로그램을 나타낸다. 실제로 이 프로그램은 초기 상태를 받아 최종 상태와 결과값을 쌍으로 반환하는 함수다. {anchorName StateMonad}`Monad` 클래스의 매개변수는 타입 인수를 하나 받아야 한다. 즉 그 타입은 {anchorTerm StateEx}`Type → Type`이어야 한다. 그래서 {anchorName StateMonad}`State`의 인스턴스를 정의할 때는 상태의 타입 {anchorName StateMonad}`σ`를 명시한다. 이 타입이 인스턴스의 매개변수가 된다.

```anchor StateMonad
instance : Monad (State σ) where
  pure x := fun s => (s, x)
  bind first next :=
    fun s =>
      let (s', x) := first s
      next x s'
```
따라서 {anchorName StateMonad}`bind`로 연결한 {anchorName StateEx}`get` 호출과 {anchorName StateEx}`set` 호출 사이에서는 상태의 타입이 바뀔 수 없다. 상태를 다루는 계산에 알맞은 규칙이다. {anchorName increment}`increment` 연산은 저장된 상태를 주어진 양만큼 늘리고 늘리기 전의 값을 반환한다.

```anchor increment
def increment (howMuch : Int) : State Int Int :=
  get >>= fun i =>
  set (i + howMuch) >>= fun () =>
  pure i
```
:::

:::paragraph
{anchorName mapMincrementOut}`mapM`에 {anchorName mapMincrementOut}`increment`를 넘기면 리스트 원소의 합을 구하는 프로그램이 된다. 가변 변수에는 지금까지의 합이 들어 있고, 결과 리스트에는 각 원소를 더하기 직전까지의 합이 차례로 담긴다. {anchorTerm mapMincrement}`mapM increment`의 타입은 {anchorTerm mapMincrement}`List Int → State Int (List Int)`이며 {anchorName StateMonad}`State`의 정의를 펼치면 {anchorTerm mapMincrement2}`List Int → Int → (Int × List Int)`가 된다. 인수로 넘길 합의 초깃값은 {anchorTerm mapMincrementOut}`0`이다.
```anchor mapMincrementOut
#eval mapM increment [1, 2, 3, 4, 5] 0
```
```anchorInfo mapMincrementOut
(15, [0, 1, 3, 6, 10])
```
:::

:::paragraph
{ref "logging"}[로그 기록 효과]는 {anchorName MonadWriter}`WithLog`로 나타낼 수 있다. {anchorName StateEx}`State`의 경우와 마찬가지로 {anchorName MonadWriter}`Monad` 인스턴스는 로그에 기록할 데이터의 타입에 대해 다형이다.

```anchor MonadWriter
instance : Monad (WithLog logged) where
  pure x := {log := [], val := x}
  bind result next :=
    let {log := thisOut, val := thisRes} := result
    let {log := nextOut, val := nextRes} := next thisRes
    {log := thisOut ++ nextOut, val := nextRes}
```
:::

:::paragraph
{anchorName saveIfEven}`saveIfEven`은 짝수를 로그에 남기고 인수 자체는 그대로 반환하는 함수다.

```anchor saveIfEven
def saveIfEven (i : Int) : WithLog Int Int :=
  (if isEven i then
    save i
   else pure ()) >>= fun () =>
  pure i
```
이 함수를 {anchorName mapMsaveIfEven}`mapM`에 넘기면 짝수를 모은 로그와 입력 그대로의 리스트를 쌍으로 얻는다.
```anchor mapMsaveIfEven
#eval mapM saveIfEven [1, 2, 3, 4, 5]
```
```anchorInfo mapMsaveIfEven
{ log := [2, 4], val := [1, 2, 3, 4, 5] }
```
:::


# 항등 모나드
%%%
tag := "Id-monad"
%%%

모나드는 실패, 예외, 로그 기록 등의 효과가 있는 프로그램을 데이터와 함수로 명시적으로 표현한다. API를 여러 용도로 쓸 수 있게 모나드로 작성했지만, 정작 그 API를 호출하는 쪽에서는 아무런 효과도 필요하지 않을 때가 있다. {termAnchor "--tech-term-identity-monad"}[]{deftech (key := "identity monad")}[*항등 모나드*](identity monad)는 아무 효과도 없는 모나드다. 덕분에 모나드 API에 순수 코드를 쓸 수 있다.

```anchor IdMonad
def Id (t : Type) : Type := t

instance : Monad Id where
  pure x := x
  bind x f := f x
```
{anchorName IdMonad}`pure`의 타입은 {anchorTerm IdMore}`α → Id α`이어야 하는데, {anchorTerm IdMore}`Id α`는 간단히 {anchorTerm IdMore}`α`로 축약된다. 마찬가지로 {anchorName IdMonad}`bind`의 타입은 {anchorTerm IdMore}`α → (α → Id β) → Id β`이어야 한다. 이 타입은 {anchorTerm IdMore}`α → (α → β) → β`로 축약되므로 두 번째 인수를 첫 번째 인수에 적용하면 결과를 얻는다.

:::paragraph
항등 모나드에서 {anchorName mapMId}`mapM`은 {anchorName Names (show:=map)}`Functor.map`와 같은 일을 한다. 다만 이렇게 호출하려면 쓰려는 모나드가 {anchorName mapMId}`Id`라는 단서를 Lean에 주어야 한다.
```anchor mapMId
def numbers := mapM (m := Id) (do return · + 1) [1, 2, 3, 4, 5]
```
어느 모나드를 쓸지 타입에서 구체적인 단서를 얻을 수 없는 문맥에서 {anchorName mapMIdId}`mapM`을 호출하면 “instance problem is stuck”이라는 메시지가 나온다.
```anchor mapMIdId
def numbers := mapM (do return · + 1) [1, 2, 3, 4, 5]
```
```anchorError mapMIdId
typeclass instance problem is stuck
  Pure ?m.6

Note: Lean will not try to resolve this typeclass instance problem because the type argument to `Pure` is a metavariable. This argument must be fully determined before Lean will try to resolve the typeclass.

Hint: Adding type annotations and supplying implicit arguments to functions can give Lean more information for typeclass resolution. For example, if you have a variable `x` that you intend to be a `Nat`, but Lean reports it as having an unresolved type like `?m`, replacing `x` with `(x : Nat)` can get typeclass resolution un-stuck.
```
:::

# 모나드 법칙
%%%
tag := "monad-contract"
%%%

{anchorName MonadContract}`BEq`와 {anchorName MonadContract}`Hashable` 인스턴스는 서로 같은 두 값의 해시가 같도록 정의해야 한다. 이와 마찬가지로 {anchorName MonadContract}`Monad`의 모든 인스턴스에도 지켜야 할 법칙이 있다. 첫째, {anchorName MonadContract}`pure`는 {anchorName MonadContract}`bind`의 왼쪽 항등원이어야 한다. 즉 {anchorTerm MonadContract}`bind (pure v) f`는 {anchorTerm MonadContract}`f v`와 같아야 한다. 둘째, {anchorName MonadContract}`pure`는 {anchorName MonadContract}`bind`의 오른쪽 항등원이어야 한다. 따라서 {anchorTerm MonadContract}`bind v pure`는 {anchorName MonadContract2}`v`와 같아야 한다. 마지막으로 {anchorName MonadContract}`bind`는 결합법칙을 만족해야 한다. 즉 {anchorTerm MonadContract}`bind (bind v f) g`는 {anchorTerm MonadContract}`bind v (fun x => bind (f x) g)`와 같아야 한다.

이 법칙은 효과가 있는 프로그램에서 일반적으로 기대하는 성질을 표현한다. {anchorName MonadContract}`pure`에는 효과가 없으므로 {anchorName MonadContract}`bind`로 다른 효과와 연결해도 결과가 달라지지 않아야 한다. {anchorName MonadContract}`bind`의 결합법칙은 각 단계가 일어나는 순서만 지키면 단계들을 어느 쪽부터 묶어 연결하든 상관없다는 뜻이다.

# 연습문제
%%%
tag := "monad-class-exercises"
%%%

## 트리의 각 원소에 함수 적용하기
%%%
tag := "Functional-Programming-in-Lean--Monads--The-Monad-Type-Class--Exercises--Mapping-on-a-Tree"
%%%

:::paragraph
{anchorName ex1}`BinTree.mapM` 함수를 정의하라. 리스트에 쓰는 {anchorName mapM}`mapM`처럼 트리의 각 데이터에 모나드 함수를 적용하되, 전위 순회 순서로 적용하라. 타입 시그니처는 다음과 같다.
```anchorTerm ex1
def BinTree.mapM [Monad m] (f : α → m β) : BinTree α → m (BinTree β)
```
:::

## Option의 모나드 법칙
%%%
tag := "Functional-Programming-in-Lean--Monads--The-Monad-Type-Class--Exercises--The-Option-Monad-Contract"
%%%

:::paragraph
먼저 {anchorName badOptionMonad}`Option`의 {anchorName badOptionMonad}`Monad` 인스턴스가 모나드 법칙을 만족하는 이유를 설득력 있게 설명하라. 그런 다음 아래 인스턴스를 살펴보라.
```anchor badOptionMonad
instance : Monad Option where
  pure x := some x
  bind opt next := none
```
두 메서드의 타입은 모두 올바르다. 그런데도 이 인스턴스가 모나드 법칙을 어기는 이유는 무엇인가?
:::
