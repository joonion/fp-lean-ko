module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad.ActualDefs"

#doc (Manual) "전체 정의" =>
%%%
file := "The-Complete-Definitions"
tag := "complete-definitions"
%%%

이제 필요한 언어 기능을 모두 살펴보았으니 Lean 표준 라이브러리에서 {anchorName HonestFunctor}`Functor`, {anchorName Applicative}`Applicative`, {anchorName Monad}`Monad`가 실제로 어떻게 정의되어 있는지 살펴보자. 정의를 온전히 이해할 수 있도록 세부 사항까지 모두 다룬다.

# Functor
%%%
tag := "complete-functor-definition"
%%%


{anchorName Applicative}`Functor` 클래스의 전체 정의에는 유니버스 다형성과 메서드의 기본 구현이 쓰인다.

```anchor HonestFunctor
class Functor (f : Type u → Type v) : Type (max (u+1) v) where
  map : {α β : Type u} → (α → β) → f α → f β
  mapConst : {α β : Type u} → α → f β → f α :=
    Function.comp map (Function.const _)
```
여기서 {anchorName HonestFunctor}`Function.comp`는 함수 합성이며 보통 {lit}`∘` 연산자로 쓴다. {anchorName HonestFunctor}`Function.const`는 _상수 함수_를 만드는 함수로, 인수를 두 개 받아 두 번째 인수를 무시한다. 인수를 하나만 주면 언제나 같은 값을 반환하는 함수가 생긴다. API가 함수를 요구하지만 인수마다 다른 결과를 계산할 필요는 없을 때 유용하다. {anchorName HonestFunctor}`Function.const`의 간단한 버전은 다음과 같다.

```anchor simpleConst
def simpleConst  (x : α) (_ : β) : α := x
```
{anchorTerm extras}`List.map`의 함수 인수 자리에 이 함수를 인수 하나에만 적용해서 넘겨 보면 그 쓰임새가 드러난다.
```anchor mapConst
#eval [1, 2, 3].map (simpleConst "same")
```
```anchorInfo mapConst
["same", "same", "same"]
```
실제 함수의 시그니처는 다음과 같다.
```anchorInfo FunctionConstType
Function.const.{u, v} {α : Sort u} (β : Sort v) (a : α) : β → α
```
여기서 타입 인수 {anchorName HonestFunctor}`β`는 명시적 인수다. 그래서 {anchorName HonestFunctor}`mapConst`의 기본 정의에서는 {anchorTerm HonestFunctor}`_`를 인수로 써서, {anchorName HonestFunctor}`Function.const`에 넘겼을 때 프로그램이 타입 검사를 통과하게 하는 유일한 타입을 Lean이 찾도록 한다. {anchorTerm unfoldCompConst}`Function.comp map (Function.const _)`는 {anchorTerm unfoldCompConst}`fun (x : α) (y : f β) => map (fun _ => x) y`와 동등하다.

{anchorName HonestFunctor}`Functor` 타입 클래스는 {anchorTerm HonestFunctor}`u+1`과 {anchorTerm HonestFunctor}`v` 중 큰 수준의 유니버스에 속한다. {anchorTerm HonestFunctor}`u`는 {anchorName HonestFunctor}`f`가 인수로 받는 타입의 유니버스 수준이고 {anchorTerm HonestFunctor}`v`는 {anchorName HonestFunctor}`f`가 반환하는 타입의 유니버스 수준이다. {anchorName HonestFunctor}`Functor` 타입 클래스를 구현하는 구조체의 유니버스 수준이 왜 {anchorTerm HonestFunctor}`u`보다 높아야 하는지 알아보기 위해 클래스의 정의를 단순화해 보자.

```anchor FunctorSimplified
class Functor (f : Type u → Type v) : Type (max (u+1) v) where
  map : {α β : Type u} → (α → β) → f α → f β
```
이 타입 클래스의 구조체 타입은 다음 귀납적 타입과 동등하다.

```anchor FunctorDatatype
inductive Functor (f : Type u → Type v) : Type (max (u+1) v) where
  | mk : ({α β : Type u} → (α → β) → f α → f β) → Functor f
```
{anchorName FunctorDatatype}`mk`에 인수로 넘기는 {lit}`map` 메서드의 구현에는 {anchorTerm FunctorDatatype}`Type u`에 속하는 타입 두 개를 인수로 받는 함수가 있다. 따라서 함수 자체의 타입은 {lit}`Type (u+1)`에 속하고, {anchorName FunctorDatatype}`Functor`의 수준도 적어도 {anchorTerm FunctorDatatype}`u+1`이어야 한다. 또 이 함수의 다른 인수에는 {anchorName FunctorDatatype}`f`를 적용해 만든 타입이 있으므로 수준은 적어도 {anchorTerm FunctorDatatype}`v`이기도 해야 한다. 이 절에서 다루는 타입 클래스에는 모두 이 성질이 있다.

# Applicative
%%%
tag := "complete-applicative-definition"
%%%

{anchorName Applicative}`Applicative` 타입 클래스는 실제로는 여러 작은 클래스로 이루어지며, 각 클래스에는 관련 메서드 중 일부가 들어 있다. 먼저 {anchorName Applicative}`Pure`와 {anchorName Applicative}`Seq`에는 각각 {anchorName Applicative}`pure`와 {anchorName Seq}`seq`가 들어 있다.

```anchor Pure
class Pure (f : Type u → Type v) : Type (max (u+1) v) where
  pure {α : Type u} : α → f α
```

```anchor Seq
class Seq (f : Type u → Type v) : Type (max (u+1) v) where
  seq : {α β : Type u} → f (α → β) → (Unit → f α) → f β
```

이 밖에도 {anchorName Applicative}`Applicative`는 {anchorName SeqRight}`SeqRight`와 그에 대응하는 {anchorName SeqLeft}`SeqLeft` 클래스에 의존한다.

```anchor SeqRight
class SeqRight (f : Type u → Type v) : Type (max (u+1) v) where
  seqRight : {α β : Type u} → f α → (Unit → f β) → f β
```

```anchor SeqLeft
class SeqLeft (f : Type u → Type v) : Type (max (u+1) v) where
  seqLeft : {α β : Type u} → f α → (Unit → f β) → f α
```

{ref "alternative"}[대안 선택과 입력 검증을 다룬 절]에서 소개한 {anchorName SeqRight}`seqRight` 함수는 효과의 관점에서 보면 이해하기 쉽다. {anchorTerm seqRightSugar (module := Examples.FunctorApplicativeMonad)}`E1 *> E2`를 풀어 쓰면 {anchorTerm seqRightSugar (module := Examples.FunctorApplicativeMonad)}`SeqRight.seqRight E1 (fun () => E2)`이다. 먼저 {anchorName seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E1`을 실행하고 이어서 {anchorName seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E2`를 실행해 {anchorName seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E2`의 결과만 남긴다고 생각하면 된다. {anchorName seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E1`의 효과에 따라 {anchorName seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E2`가 실행되지 않을 수도, 여러 번 실행될 수도 있다. 실제로 {anchorName SeqRight}`f`에 {anchorName Monad}`Monad` 인스턴스가 있으면 {anchorTerm seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E1 *> E2`는 {lit}`do let _ ← E1; E2`와 동등하다. 다만 {anchorName SeqRight}`seqRight`는 {anchorName Validate (module:=Examples.FunctorApplicativeMonad)}`Validate`처럼 모나드가 아닌 타입에도 쓸 수 있다.

짝을 이루는 {anchorName SeqLeft}`seqLeft`도 거의 같지만 가장 왼쪽 식의 값을 반환한다. {anchorTerm seqLeftSugar}`E1 <* E2`를 풀어 쓰면 {anchorTerm seqLeftSugar}`SeqLeft.seqLeft E1 (fun () => E2)`이다. {anchorTerm seqLeftType}`SeqLeft.seqLeft`의 타입은 {anchorTerm seqLeftType}`f α → (Unit → f β) → f α`로, {anchorName SeqRight}`seqRight`의 타입과 비교하면 {anchorTerm SeqLeft}`f α`를 반환한다는 점만 다르다. {anchorTerm seqLeftSugar}`E1 <* E2`는 먼저 {anchorName seqLeftSugar}`E1`을 실행한 다음 {anchorName seqLeftSugar}`E2`를 실행하고, 처음 구한 {anchorName seqLeftSugar}`E1`의 결과를 반환하는 프로그램으로 이해할 수 있다. {anchorName SeqLeft}`f`에 {anchorName Monad}`Monad` 인스턴스가 있으면 {anchorTerm seqLeftSugar}`E1 <* E2`는 {lit}`do let x ← E1; _ ← E2; pure x`와 동등하다. 일반적으로 {anchorName SeqLeft}`seqLeft`는 입력 검증이나 파싱처럼 값 자체를 바꾸지 않고 검사 조건을 추가하고 싶을 때 유용하다.

{anchorName Applicative}`Applicative`의 정의는 이 클래스들과 {anchorName Applicative}`Functor`를 모두 상속한다.

```anchor Applicative
class Applicative (f : Type u → Type v)
    extends Functor f, Pure f, Seq f, SeqLeft f, SeqRight f where
  map      := fun x y => Seq.seq (pure x) fun _ => y
  seqLeft  := fun a b => Seq.seq (Functor.map (Function.const _) a) b
  seqRight := fun a b => Seq.seq (Functor.map (Function.const _ id) a) b
```
{anchorName Applicative}`Applicative`를 빠짐없이 구현하려면 {anchorName Applicative}`pure`와 {anchorName Seq}`seq`만 정의하면 된다. {anchorName Applicative}`Functor`, {anchorName SeqLeft}`SeqLeft`, {anchorName SeqRight}`SeqRight`의 모든 메서드에는 기본 정의가 있기 때문이다. {anchorName HonestFunctor}`Functor`의 {anchorName HonestFunctor}`mapConst` 메서드에도 {anchorName Applicative}`Functor.map`을 이용한 기본 구현이 있다. 이런 기본 구현은 동작이 동등하면서 효율이 더 좋은 함수가 있을 때만 재정의해야 한다. 기본 구현은 자동으로 얻는 코드인 동시에 올바른 동작의 명세이기도 하다.

{anchorName SeqLeft}`seqLeft`의 기본 구현은 무척 짧다. 일부 이름을 간편한 표기로 바꾸거나 그 정의를 펼치면 다른 각도에서 볼 수 있다. 다음 식을
```anchorTerm unfoldMapConstSeqLeft
Seq.seq (Functor.map (Function.const _) a) b
```
이렇게 다시 써 보자.
```anchorTerm unfoldMapConstSeqLeft
fun a b => Seq.seq ((fun x _ => x) <$> a) b
```
{anchorTerm unfoldMapConstSeqLeft}`(fun x _ => x) <$> a`는 무슨 뜻일까? {anchorName unfoldMapConstSeqLeft}`a`의 타입은 {anchorTerm unfoldMapConstSeqLeft}`f α`이고 {anchorName unfoldMapConstSeqLeft}`f`는 펑터다. {anchorName unfoldMapConstSeqLeft}`f`가 {anchorName extras}`List`이면 {anchorTerm mapConstList}`(fun x _ => x) <$> [1, 2, 3]`의 평가 결과는 {anchorTerm mapConstList}`[fun _ => 1, fun _ => 2, fun _ => 3`이다. {anchorName unfoldMapConstSeqLeft}`f`가 {anchorName mapConstOption}`Option`이면 {anchorTerm mapConstOption}`(fun x _ => x) <$> some "hello"`의 평가 결과는 {anchorTerm mapConstOption}`some (fun _ => "hello")`이다. 두 경우 모두 펑터 안의 값이 인수를 무시하고 원래 값을 돌려주는 함수로 바뀐다. 이렇게 얻은 함수를 {anchorName Seq}`seq`와 함께 쓰면 {anchorName Seq}`seq`의 두 번째 인수에서 나온 값은 버리게 된다.

{anchorName SeqRight}`seqRight`의 기본 구현도 비슷하다. 다만 {anchorName FunctionConstType}`Function.const`에 인수 {anchorName Applicative}`id`가 하나 더 있다. 이번에도 먼저 익숙한 표기로 바꾸고 몇몇 이름을 그 정의로 바꿔 보면 이해하기 쉽다.
```anchorEvalSteps unfoldMapConstSeqRight
fun a b => Seq.seq (Functor.map (Function.const _ id) a) b
===>
fun a b => Seq.seq ((fun _ => id) <$> a) b
===>
fun a b => Seq.seq ((fun _ => fun x => x) <$> a) b
===>
fun a b => Seq.seq ((fun _ x => x) <$> a) b
```
{anchorTerm unfoldMapConstSeqRight}`(fun _ x => x) <$> a`는 무슨 뜻일까? 이번에도 예를 들어 보자. {anchorTerm mapConstIdList}`fun _ x => x) <$> [1, 2, 3]`는 {anchorTerm mapConstIdList}`[fun x => x, fun x => x, fun x => x]`와 동등하고 {anchorTerm mapConstIdOption}`(fun _ x => x) <$> some "hello"`는 {anchorTerm mapConstIdOption}`some (fun x => x)`와 동등하다. 즉 {anchorTerm unfoldMapConstSeqRight}`(fun _ x => x) <$> a`는 {anchorName unfoldMapConstSeqRight}`a`의 전체 구조를 유지하면서 각각의 값을 항등 함수로 바꾼다. 효과의 관점에서 보면 {anchorName Seq}`seq`와 함께 쓸 때 {anchorName unfoldMapConstSeqRight}`a`의 부수 효과는 일어나지만 거기서 나온 값은 버린다.

역자주: 바로 위의 리스트 예시에서 원문은 람다식 앞의 여는 괄호를 빠뜨렸다. 예제 소스에서는 람다식 전체를 괄호로 묶는다.

# Monad
%%%
tag := "complete-monad-definition"
%%%

{anchorName Applicative}`Applicative`를 구성하는 연산을 각각 별도의 타입 클래스로 분리했듯이 {anchorName Bind}`Bind`도 독자적인 클래스다.

```anchor Bind
class Bind (m : Type u → Type v) where
  bind : {α β : Type u} → m α → (α → m β) → m β
```
{anchorName Monad}`Monad`는 {anchorName Applicative}`Applicative`에 {anchorName Bind}`Bind`를 더해 상속한다.

```anchor Monad
class Monad (m : Type u → Type v) : Type (max (u+1) v)
    extends Applicative m, Bind m where
  map      f x := bind x (Function.comp pure f)
  seq      f x := bind f fun y => Functor.map y (x ())
  seqLeft  x y := bind x fun a => bind (y ()) (fun _ => pure a)
  seqRight x y := bind x fun _ => y ()
```
계층 전체에서 어떤 메서드를 상속하고 어떤 메서드에 기본 정의가 있는지 따라가 보면 {anchorName Monad}`Monad` 인스턴스에는 {anchorName Bind}`bind`와 {anchorName Pure}`pure`의 구현만 있으면 된다는 사실을 알 수 있다. 즉 {anchorName Monad}`Monad` 인스턴스에서 {anchorName Seq}`seq`, {anchorName SeqLeft}`seqLeft`, {anchorName SeqRight}`seqRight`, {anchorName HonestFunctor}`map`, {anchorName HonestFunctor}`mapConst`의 구현을 자동으로 얻는다. API를 사용하는 쪽에서 보면 {anchorName Monad}`Monad` 인스턴스가 있는 타입에는 {anchorName Bind}`Bind`, {anchorName Pure}`Pure`, {anchorName Seq}`Seq`, {anchorName Applicative}`Functor`, {anchorName SeqLeft}`SeqLeft`, {anchorName SeqRight}`SeqRight` 인스턴스도 있다.


# 연습문제
%%%
tag := "complete-functor-applicative-monad-exercises"
%%%

 1. {anchorName mapConstOption}`Option`과 {anchorName ApplicativeExcept (module:=Examples.FunctorApplicativeMonad)}`Except` 같은 예를 직접 풀어 보며 {anchorName Monad}`Monad`에서 제공하는 {anchorName HonestFunctor}`map`, {anchorName Seq}`seq`, {anchorName SeqLeft}`seqLeft`, {anchorName SeqRight}`seqRight`의 기본 구현을 이해하라. 구체적으로는 기본 정의에 각 타입의 {anchorName Bind}`bind`와 {anchorName Pure}`pure` 정의를 대입하고 식을 단순화해, {anchorName HonestFunctor}`map`, {anchorName Seq}`seq`, {anchorName SeqLeft}`seqLeft`, {anchorName SeqRight}`seqRight`를 직접 구현했을 때와 같은 결과를 얻어라.
 2. 종이나 텍스트 파일에 {anchorName HonestFunctor}`map`과 {anchorName Seq}`seq`의 기본 구현이 {anchorName Applicative}`Functor`와 {anchorName Applicative}`Applicative`의 법칙을 만족한다는 증명을 작성하라. 이 논증에는 {anchorName Monad}`Monad` 법칙과 보통의 식 평가 규칙을 쓸 수 있다.
