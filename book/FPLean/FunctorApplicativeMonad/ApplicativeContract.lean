module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad"

#doc (Manual) "애플리커티브 법칙" =>
%%%
tag := "applicative-laws"
file := "The-Applicative-Contract"
%%%

{anchorName ApplicativeLaws}`Functor`와 {anchorName ApplicativeLaws}`Monad`에 법칙이 있고 {anchorName SizedCreature}`BEq`와 {anchorName MonstrousAssistantMore}`Hashable`를 함께 구현하는 타입이 지켜야 할 규칙이 있듯이, {anchorName ApplicativeLaws}`Applicative`의 모든 인스턴스에도 지켜야 할 법칙이 있다.

애플리커티브 펑터가 지켜야 할 법칙은 네 가지다.
1. 항등 함수를 보존해야 한다. 즉 {anchorTerm ApplicativeLaws}`pure id <*> v = v`이다.
2. 함수 합성을 보존해야 한다. 즉 {anchorTerm ApplicativeLaws}`pure (· ∘ ·) <*> u <*> v <*> w = u <*> (v <*> w)`이다.
3. 순수 연산을 차례로 연결해도 별도의 효과가 생기지 않는다. 즉 {anchorTerm ApplicativeLaws}`pure f <*> pure x`{lit}` = `{anchorTerm ApplicativeLaws}`pure (f x)`이다.
4. 순수 연산의 순서는 결과에 영향을 주지 않는다. 즉 {anchorTerm ApplicativeLaws}`u <*> pure x = pure (fun f => f x) <*> u`이다.

{anchorTerm ApplicativeOption}`Applicative Option` 인스턴스가 이 법칙들을 만족하는지 확인하려면 먼저 {anchorName ApplicativeLaws}`pure`를 {anchorName ApplicativeOption}`some`으로 펼쳐 보자.

첫 번째 법칙은 {anchorTerm ApplicativeOptionLaws1}`some id <*> v = v`라는 것이다. {anchorName ApplicativeOption}`Option`에서 {anchorName fakeSeq}`seq`의 정의에 따르면 이 식은 {anchorTerm ApplicativeOptionLaws1}`id <$> v = v`와 같은 뜻이다. 이는 이미 확인한 {anchorName ApplicativeLaws}`Functor` 법칙 중 하나다.

두 번째 법칙은 {anchorTerm ApplicativeOptionLaws2}`some (· ∘ ·) <*> u <*> v <*> w = u <*> (v <*> w)`라는 것이다. {anchorName ApplicativeOptionLaws2}`u`, {anchorName ApplicativeOptionLaws2}`v`, {anchorName ApplicativeOptionLaws2}`w` 중 하나라도 {anchorName ApplicativeOption}`none`이면 양변이 모두 {anchorName ApplicativeOption}`none`이므로 등식이 성립한다. {anchorName ApplicativeOptionLaws2}`u`가 {anchorTerm OptionHomomorphism1}`some f`이고 {anchorName ApplicativeOptionLaws2}`v`가 {anchorTerm OptionHomomorphism1}`some g`이며 {anchorName ApplicativeOptionLaws2}`w`가 {anchorTerm OptionHomomorphism1}`some x`이라고 가정하면 확인할 등식은 {anchorTerm OptionHomomorphism}`some (· ∘ ·) <*> some f <*> some g <*> some x = some f <*> (some g <*> some x)`이다. 양변을 평가하면 결과가 같다.
```anchorEvalSteps OptionHomomorphism1
some (· ∘ ·) <*> some f <*> some g <*> some x
===>
some (f ∘ ·) <*> some g <*> some x
===>
some (f ∘ g) <*> some x
===>
some ((f ∘ g) x)
===>
some (f (g x))
```
```anchorEvalSteps OptionHomomorphism2
some f <*> (some g <*> some x)
===>
some f <*> (some (g x))
===>
some (f (g x))
```

세 번째 법칙은 {anchorName fakeSeq}`seq`의 정의에서 바로 나온다.
```anchorEvalSteps OptionPureSeq
some f <*> some x
===>
f <$> some x
===>
some (f x)
```

네 번째 법칙에서는 {anchorName ApplicativeLaws}`u`가 {anchorTerm OptionPureSeq}`some f`라고 가정하자. {anchorName AlternativeOption}`none`이면 양변이 모두 {anchorName AlternativeOption}`none`이기 때문이다. {anchorTerm OptionPureSeq}`some f <*> some x`를 평가하면 바로 {anchorTerm OptionPureSeq}`some (f x)`가 나오고 {anchorTerm OptionPureSeq2}`some (fun g => g x) <*> some f`를 평가해도 같은 결과가 나온다.


# 모든 애플리커티브 펑터는 펑터다
%%%
tag := "applicatives-are-functors"
%%%

{anchorName ApplicativeMap}`Applicative`의 두 연산만 있으면 {anchorName ApplicativeMap}`map`을 정의할 수 있다.

```anchor ApplicativeMap
def map [Applicative f] (g : α → β) (x : f α) : f β :=
  pure g <*> x
```

다만 이 정의로 {anchorName ApplicativeLaws}`Functor`를 구현하려면 {anchorName ApplicativeLaws}`Applicative` 법칙이 {anchorName ApplicativeLaws}`Functor` 법칙을 보장해야 한다. {anchorName ApplicativeLaws}`Functor`의 첫 번째 법칙 {anchorTerm AppToFunTerms}`id <$> x = x`는 {anchorName ApplicativeLaws}`Applicative`의 첫 번째 법칙에서 바로 따라온다. {anchorName ApplicativeLaws}`Functor`의 두 번째 법칙은 {anchorTerm AppToFunTerms}`map (f ∘ g) x = map f (map g x)`이다. 여기서 {anchorName AppToFunTerms}`map`의 정의를 펼치면 {anchorTerm AppToFunTerms}`pure (f ∘ g) <*> x = pure f <*> (pure g <*> x)`가 된다. 순수 연산을 차례로 연결해도 별도의 효과가 생기지 않는다는 법칙을 쓰면 좌변을 {anchorTerm AppToFunTerms}`pure (· ∘ ·) <*> pure f <*> pure g <*> x`로 다시 쓸 수 있다. 이제 이 등식은 애플리커티브 펑터가 함수 합성을 보존한다는 법칙의 한 예다.

따라서 {anchorName ApplicativeMap}`Applicative`가 {anchorName ApplicativeLaws}`Functor`를 상속하게 하고 {anchorName ApplicativeExtendsFunctorOne}`pure`와 {anchorName ApplicativeExtendsFunctorOne}`seq`로 {anchorTerm ApplicativeExtendsFunctorOne}`map`의 기본 정의를 제공할 수 있다.

```anchor ApplicativeExtendsFunctorOne
class Applicative (f : Type → Type) extends Functor f where
  pure : α → f α
  seq : f (α → β) → (Unit → f α) → f β
  map g x := seq (pure g) (fun () => x)
```

# 모든 모나드는 애플리커티브 펑터다
%%%
tag :="monads-are-applicative"
%%%

{anchorName MonadExtends}`Monad` 인스턴스에는 이미 {anchorName MonadSeq}`pure`의 구현이 필요하다. 여기에 {anchorName MonadExtends}`bind`가 있으면 {anchorName MonadSeq}`seq`를 정의하기에 충분하다.

```anchor MonadSeq
def seq [Monad m] (f : m (α → β)) (x : Unit → m α) : m β := do
  let g ← f
  let y ← x ()
  pure (g y)
```
이번에도 {anchorName MonadSeq}`Monad` 법칙에서 {anchorName MonadExtends}`Applicative` 법칙이 따라온다는 것을 확인하면, {anchorName MonadSeq}`Monad`가 {anchorName MonadExtends}`Applicative`를 상속할 때 이 정의를 {anchorTerm MonadExtends}`seq`의 기본 정의로 쓸 수 있다.

이 절의 나머지 부분에서는 {anchorName MonadExtends}`bind`를 바탕으로 구현한 {anchorTerm MonadExtends}`seq`가 실제로 {anchorName MonadExtends}`Applicative` 법칙을 만족하는지 보인다. 함수형 프로그래밍의 매력 중 하나는 {ref "evaluating"}[책 앞부분의 식 평가 절]에서 본 평가 규칙만으로 종이와 연필을 들고 이런 논증을 직접 따라갈 수 있다는 점이다. 읽으면서 각 연산이 무엇을 뜻하는지 생각해 보면 이해하는 데 도움이 된다.

{kw}`do` 표기법을 {lit}`>>=`의 명시적 호출로 바꾸면 {anchorName MonadSeqDesugar}`Monad` 법칙을 적용하기 쉽다.

```anchor MonadSeqDesugar
def seq [Monad m] (f : m (α → β)) (x : Unit → m α) : m β :=
  f >>= fun g =>
  x () >>= fun y =>
  pure (g y)
```


항등 함수를 보존하는지 확인하려면 {anchorTerm mSeqRespIdInit}`seq (pure id) (fun () => v) = v`인지 보면 된다. 좌변은 {anchorTerm mSeqRespIdInit}`pure id >>= fun g => (fun () => v) () >>= fun y => pure (g y)`와 같다. 가운데서 유닛 값을 받는 함수의 호출을 바로 계산하면 {anchorTerm mSeqRespIdInit}`pure id >>= fun g => v >>= fun y => pure (g y)`가 된다. {anchorName mSeqRespIdInit}`pure`가 {anchorTerm mSeqRespIdInit}`>>=`의 왼쪽 항등원이므로 이는 {anchorTerm mSeqRespIdInit}`v >>= fun y => pure (id y)`와 같고, 한 단계 더 계산하면 {anchorTerm mSeqRespIdInit}`v >>= fun y => pure y`이다. {anchorTerm mSeqRespIdInit}`fun x => f x`가 {anchorName mSeqRespIdInit}`f`와 같으므로 이 식은 {anchorTerm mSeqRespIdInit}`v >>= pure`와 같다. 끝으로 {anchorName mSeqRespIdInit}`pure`가 {anchorTerm mSeqRespIdInit}`>>=`의 오른쪽 항등원이므로 {anchorName mSeqRespIdInit}`v`를 얻는다.

이런 비형식적 추론은 배치를 조금만 바꾸면 더 쉽게 읽을 수 있다. 다음 표기에서 “{lit}`EXPR1 ={ REASON }= EXPR2`”은 “{lit}`REASON`이므로 {lit}`EXPR1`는 {lit}`EXPR2`와 같다”로 읽으면 된다.

```anchorEqSteps mSeqRespId
pure id >>= fun g => v >>= fun y => pure (g y)
={
/-- `pure`는 `>>=`의 왼쪽 항등원이다. -/
by simp [LawfulMonad.pure_bind]
}=
v >>= fun y => pure (id y)
={
/-- `id` 호출을 축약한다. -/
}=
v >>= fun y => pure y
={
/-- `fun x => f x`는 `f`와 같다. -/
by
  have {α β } {f : α → β} : (fun x => f x) = (f) := rfl
  rfl
}=
v >>= pure
={
/-- `pure`는 `>>=`의 오른쪽 항등원이다. -/
by simp
}=
v
```



함수 합성을 보존하는지 확인하려면 {anchorTerm ApplicativeLaws}`pure (· ∘ ·) <*> u <*> v <*> w = u <*> (v <*> w)`인지 보면 된다. 먼저 {lit}`<*>`를 앞에서 정의한 {anchorName MonadSeqDesugar}`seq`로 바꾼다. 그런 다음 {anchorName ApplicativeLaws}`Monad` 법칙 중 항등원 법칙과 결합법칙을 차례로 적용하면 한쪽 식에서 다른 쪽 식을 얻는다. 단계가 다소 많지만 과정은 다음과 같다.
```anchorEqSteps mSeqRespComp
seq (seq (seq (pure (· ∘ ·)) (fun _ => u))
      (fun _ => v))
  (fun _ => w)
={
/-- `seq`의 정의를 사용한다. -/
}=
((pure (· ∘ ·) >>= fun f =>
   u >>= fun x =>
   pure (f x)) >>= fun g =>
  v >>= fun y =>
  pure (g y)) >>= fun h =>
 w >>= fun z =>
 pure (h z)
={
/-- `pure`는 `>>=`의 왼쪽 항등원이다. -/
by simp only [LawfulMonad.pure_bind]
}=
((u >>= fun x =>
   pure (x ∘ ·)) >>= fun g =>
   v >>= fun y =>
  pure (g y)) >>= fun h =>
 w >>= fun z =>
 pure (h z)
={
/-- 식의 구조가 잘 드러나도록 괄호를 넣는다. -/
}=
((u >>= fun x =>
   pure (x ∘ ·)) >>= (fun g =>
   v >>= fun y =>
  pure (g y))) >>= fun h =>
 w >>= fun z =>
 pure (h z)
={
/-- `>>=`의 결합 법칙을 적용한다. -/
by simp only [LawfulMonad.bind_assoc]
}=
(u >>= fun x =>
  pure (x ∘ ·) >>= fun g =>
 v  >>= fun y => pure (g y)) >>= fun h =>
 w >>= fun z =>
 pure (h z)
={
/-- `pure`는 `>>=`의 왼쪽 항등원이다. -/
by simp only [LawfulMonad.pure_bind]
}=
(u >>= fun x =>
  v >>= fun y =>
  pure (x ∘ y)) >>= fun h =>
 w >>= fun z =>
 pure (h z)
={
/-- `>>=`의 결합 법칙을 적용한다. -/
by simp only [LawfulMonad.bind_assoc]
}=
u >>= fun x =>
v >>= fun y =>
pure (x ∘ y) >>= fun h =>
w >>= fun z =>
pure (h z)
={
/-- `pure`는 `>>=`의 왼쪽 항등원이다. -/
by simp [bind_pure_comp]; rfl
}=
u >>= fun x =>
v >>= fun y =>
w >>= fun z =>
pure ((x ∘ y) z)
={
/-- 함수 합성의 정의를 사용한다. -/
}=
u >>= fun x =>
v >>= fun y =>
w >>= fun z =>
pure (x (y z))
={
/--
이제 거꾸로 진행해 보자!
`pure`는 `>>=`의 왼쪽 항등원이다.
-/
by simp
}=
u >>= fun x =>
v >>= fun y =>
w >>= fun z =>
pure (y z) >>= fun q =>
pure (x q)
={
/-- `>>=`의 결합 법칙을 적용한다. -/
by simp
}=
u >>= fun x =>
v >>= fun y =>
 (w >>= fun p =>
  pure (y p)) >>= fun q =>
 pure (x q)
={
/-- `>>=`의 결합 법칙을 적용한다. -/
by simp
}=
u >>= fun x =>
 (v >>= fun y =>
  w >>= fun q =>
  pure (y q)) >>= fun z =>
 pure (x z)
={
/-- 여기에 `seq`의 정의가 들어 있다. -/
}=
u >>= fun x =>
seq v (fun () => w) >>= fun q =>
pure (x q)
={
/-- 여기에도 `seq`의 정의가 들어 있다. -/
}=
seq u (fun () => seq v (fun () => w))
```


순수 연산을 차례로 연결해도 별도의 효과가 생기지 않음은 다음과 같이 확인한다.
```anchorEqSteps mSeqPureNoOp
seq (pure f) (fun () => pure x)
={
/-- `seq`를 그 정의로 바꾼다. -/
}=
pure f >>= fun g =>
pure x >>= fun y =>
pure (g y)
={
/-- `pure`는 `>>=`의 왼쪽 항등원이다. -/
by simp
}=
pure f >>= fun g =>
pure (g x)
={
/-- `pure`는 `>>=`의 왼쪽 항등원이다. -/
by simp
}=
pure (f x)
```


마지막으로 순수 연산의 순서가 결과에 영향을 주지 않는지도 확인해 보자.
```anchorEqSteps mSeqPureNoOrder
seq u (fun () => pure x)
={
/-- `seq`의 정의를 사용한다. -/
}=
u >>= fun f =>
pure x >>= fun y =>
pure (f y)
={
/-- `pure`는 `>>=`의 왼쪽 항등원이다. -/
by simp
}=
u >>= fun f =>
pure (f x)
={
/-- 법칙을 적용할 수 있도록 식을 동등한 다른 식으로 바꾼다. -/
}=
u >>= fun f =>
pure ((fun g => g x) f)
={
/-- `pure`는 `>>=`의 왼쪽 항등원이다. -/
by simp [LawfulMonad.pure_bind]
}=
pure (fun g => g x) >>= fun h =>
u >>= fun f =>
pure (h f)
={
/-- `seq`의 정의를 사용한다. -/
}=
seq (pure (fun f => f x)) (fun () => u)
```


이로써 {anchorName ApplicativeLaws}`Monad`가 {anchorName ApplicativeLaws}`Applicative`를 상속하게 하고 {anchorTerm MonadExtends}`seq`의 기본 정의를 제공할 수 있다.

```anchor MonadExtends
class Monad (m : Type → Type) extends Applicative m where
  bind : m α → (α → m β) → m β
  seq f x :=
    bind f fun g =>
    bind (x ()) fun y =>
    pure (g y)
```
{anchorName MonadExtends}`Applicative` 자체가 {anchorTerm ApplicativeExtendsFunctorOne}`map`의 기본 정의를 제공하므로 {anchorName MonadExtends}`Monad` 인스턴스마다 {anchorName MonadExtends}`Applicative` 인스턴스와 {anchorName ApplicativeExtendsFunctorOne}`Functor` 인스턴스도 자동으로 생긴다.

# 추가 조건
%%%
tag := "additional-stipulations"
%%%

{anchorName ApplicativeLaws}`Functor`, {anchorName ApplicativeLaws}`Applicative`, {anchorName ApplicativeLaws}`Monad`를 함께 구현할 때는 각 타입 클래스의 법칙을 지키는 것 외에도 각 연산이 앞의 기본 구현과 동등하게 동작해야 한다. 다시 말해 어떤 타입이 {anchorName ApplicativeLaws}`Applicative`와 {anchorName ApplicativeLaws}`Monad` 인스턴스를 모두 제공한다면 {anchorTerm MonadExtends}`seq`는 {anchorName MonadSeq}`Monad` 인스턴스에서 나오는 기본 구현과 똑같이 동작해야 한다. 다형 함수를 고쳐 쓰면서 {lit}`>>=`를 그와 동등한 {lit}`<*>`로 바꾸거나 {lit}`<*>`를 그와 동등한 {lit}`>>=`로 바꿀 수 있기 때문이다. 이렇게 고쳐도 그 코드를 쓰는 프로그램의 의미가 달라져서는 안 된다.

이 규칙을 보면 {anchorName ValidateAndThen}`Validate.andThen`으로 {anchorName ApplicativeLaws}`Monad` 인스턴스의 {anchorName MonadExtends}`bind`를 구현하지 않은 이유를 알 수 있다. 그 자체로는 모나드 법칙을 만족한다. 하지만 이 연산으로 {anchorTerm MonadExtends}`seq`를 구현하면 기존 {anchorTerm MonadExtends}`seq`와 동작이 달라진다. 차이를 확인하기 위해 두 계산이 모두 오류를 반환하는 경우를 보자. 기대하는 오류는 두 개다. 하나는 함수를 검증할 때 나오는 오류로, 그 함수에 앞서 넘긴 인수에서 발생했을 수도 있다. 다른 하나는 인수를 검증할 때 나온다.

```anchor counterexample
def notFun : Validate String (Nat → String) :=
  .errors { head := "First error", tail := [] }

def notArg : Validate String Nat :=
  .errors { head := "Second error", tail := [] }
```

{anchorName Validate}`Validate`의 {anchorName ApplicativeValidate}`Applicative` 인스턴스에서 가져온 {lit}`<*>`로 두 계산을 조합하면 사용자에게 오류가 두 개 다 전달된다.
```anchorEvalSteps realSeq
notFun <*> notArg
===>
match notFun with
| .ok g => g <$> notArg
| .errors errs =>
  match notArg with
  | .ok _ => .errors errs
  | .errors errs' => .errors (errs ++ errs')
===>
match notArg with
| .ok _ =>
  .errors { head := "First error", tail := [] }
| .errors errs' =>
  .errors ({ head := "First error", tail := [] } ++ errs')
===>
.errors
  ({ head := "First error", tail := [] } ++
   { head := "Second error", tail := []})
===>
.errors {
  head := "First error",
  tail := ["Second error"]
}
```

반면 {lit}`>>=`로 구현한 {anchorName MonadSeqDesugar}`seq`를 쓰면 첫 번째 오류만 얻는다. 여기서는 그 연산을 {anchorName fakeSeq}`andThen`으로 고쳐 썼다.
```anchorEvalSteps fakeSeq
seq notFun (fun () => notArg)
===>
notFun.andThen fun g =>
notArg.andThen fun y =>
pure (g y)
===>
match notFun with
| .errors errs => .errors errs
| .ok val =>
  (fun g =>
    notArg.andThen fun y =>
    pure (g y)) val
===>
.errors { head := "First error", tail := [] }
```
