module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.MonadTransformers.Defs"

#doc (Manual) "모나드 조립하기" =>
%%%
file := "A-Monad-Construction-Kit"
tag := "Functional-Programming-in-Lean--Monad-Transformers--A-Monad-Construction-Kit"
%%%

유용한 모나드 변환기는 {anchorName m}`ReaderT` 말고도 많다. 이 절에서는 몇 가지 변환기를 더 살펴본다. 각 모나드 변환기에는 다음 요소가 있다.
 1. 모나드를 인수로 받는 정의 또는 데이터 타입 {anchorName general}`T`. 타입은 {anchorTerm general}`(Type u → Type v) → Type u → Type v`와 비슷해야 하며, 모나드 앞에 인수를 더 받을 수도 있다.
 2. {anchorTerm general}`Monad m` 인스턴스를 이용하는 {anchorTerm general}`T m`의 {anchorName general}`Monad` 인스턴스. 이 인스턴스 덕분에 변환 결과를 모나드로 쓸 수 있다.
 3. 임의의 모나드 {anchorName general}`m`에 대해 {anchorTerm general}`m α` 타입의 작업을 {anchorTerm general}`T m α` 타입의 작업으로 바꾸는 {anchorName general}`MonadLift` 인스턴스. 기저 모나드의 작업을 변환된 모나드에서 쓸 수 있게 한다.

또한 적어도 기저 모나드의 {anchorName general}`Monad` 인스턴스가 모나드 법칙을 지킨다면 변환기의 {anchorName general}`Monad` 인스턴스도 {anchorName general}`Monad` 법칙을 지켜야 한다. 아울러 {anchorTerm general}`monadLift (pure x : m α)`는 변환된 모나드의 {anchorTerm general}`pure x`와 동등해야 한다. {anchorName general}`monadLift`는 {anchorName MonadStateT}`bind`에 대해 분배되어야 한다. 즉 {anchorTerm general}`monadLift (x >>= f : m α)`과 {anchorTerm general}`(monadLift x : m α) >>= fun y => monadLift (f y)`이 같아야 한다.

여러 모나드 변환기는 {anchorName m}`MonadReader`처럼 그 모나드에서 실제로 쓸 수 있는 효과를 나타내는 타입 클래스도 정의한다. 그러면 더 유연하게 프로그래밍할 수 있다. 프로그램은 인터페이스에만 의존하고, 기저 모나드를 어느 변환기로 구현할지까지 제한하지 않아도 된다. 프로그램은 타입 클래스로 요구 사항을 표현하고, 모나드 변환기는 그 요구를 충족할 편리한 방법을 제공한다.


# {lit}`OptionT`로 실패 표현하기
%%%
tag := "OptionT"
%%%

{anchorName OptionExcept}`Option` 모나드가 나타내는 실패와 {anchorName M1eval}`Except` 모나드가 나타내는 예외에는 각각 대응하는 변환기가 있다. {anchorName OptionTdef}`Option`의 경우에는 모나드 안에 {anchorName OptionTdef}`α` 타입의 값이 들어가던 자리에 {anchorTerm OptionTdef}`Option α` 타입의 값을 담아 실패를 추가한다. 예를 들어 {anchorTerm m}`IO (Option α)`는 {anchorName m}`α` 타입의 값을 반환하지 못할 수도 있는 {anchorName m}`IO` 작업을 나타낸다. 여기서 모나드 변환기 {anchorName OptionTdef}`OptionT`의 정의를 얻는다.

```anchor OptionTdef
def OptionT (m : Type u → Type v) (α : Type u) : Type v :=
  m (Option α)
```

{anchorName OptionTdef}`OptionT`의 사용 예로 사용자에게 질문하는 프로그램을 살펴보자. 함수 {anchorName getSomeInput}`getSomeInput`은 한 줄을 입력받아 양 끝의 공백을 제거한다. 남은 문자열이 비어 있지 않으면 그 문자열을 반환하고, 공백 이외의 문자가 하나도 없으면 실패한다.

```anchor getSomeInput
def getSomeInput : OptionT IO String := do
  let input ← (← IO.getStdin).getLine
  let trimmed := input.trimAscii
  if trimmed.isEmpty then
    failure
  else pure trimmed.copy
```
이 응용 프로그램에서는 사용자 이름과 가장 좋아하는 딱정벌레 종을 기록한다.

```anchor UserInfo
structure UserInfo where
  name : String
  favoriteBeetle : String
```
사용자 입력을 요청하는 코드는 {anchorName m}`IO`만 쓰는 함수만큼 간결하다.

```anchor getUserInfo
def getUserInfo : OptionT IO UserInfo := do
  IO.println "What is your name?"
  let name ← getSomeInput
  IO.println "What is your favorite species of beetle?"
  let beetle ← getSomeInput
  pure ⟨name, beetle⟩
```
다만 이 함수는 {anchorName m}`IO` 단독이 아니라 {anchorTerm getSomeInput}`OptionT IO` 문맥에서 실행된다. 따라서 첫 번째 {anchorName getSomeInput}`getSomeInput` 호출이 실패하면 {anchorName getUserInfo}`getUserInfo` 전체가 실패하고, 딱정벌레에 관한 질문에는 이르지도 않는다. 주 함수 {anchorName interact}`interact`는 {anchorName m}`IO`만 쓰는 문맥에서 {anchorName interact}`getUserInfo`를 호출하므로 안쪽의 {anchorName m}`Option`에 패턴 매칭해 성공 여부를 확인할 수 있다.

```anchor interact
def interact : IO Unit := do
  match ← getUserInfo with
  | none =>
    IO.eprintln "Missing info"
  | some ⟨name, beetle⟩ =>
    IO.println s!"Hello {name}, whose favorite beetle is {beetle}."
```

## 모나드 인스턴스
%%%
tag := "OptionT-monad-instance"
%%%

모나드 인스턴스를 작성하다 보면 난점이 드러난다. 타입을 보면 {anchorName MonadExceptT}`pure`는 기저 모나드 {anchorName firstMonadOptionT}`m`의 {anchorName MonadMissingUni}`pure`와 {anchorName firstMonadOptionT}`some`을 함께 써야 한다. {anchorName m}`Option`의 {anchorName firstMonadOptionT}`bind`가 첫 번째 인수에 따라 분기하고 {anchorName firstMonadOptionT}`none`를 전파하듯이, {anchorName firstMonadOptionT}`OptionT`의 {anchorName firstMonadOptionT}`bind`도 첫 번째 인수인 모나드 작업을 실행하고 결과에 따라 분기해 {anchorName firstMonadOptionT}`none`를 전파해야 한다. 이 구상대로 정의하면 다음과 같지만 Lean은 이 정의를 받아들이지 않는다.
```anchor firstMonadOptionT
instance [Monad m] : Monad (OptionT m) where
  pure x := pure (some x)
  bind action next := do
    match (← action) with
    | none => pure none
    | some v => next v
```
오류 메시지에는 뜻을 짐작하기 어려운 타입 불일치가 나타난다.
```anchorError firstMonadOptionT
Application type mismatch: The argument
  some x
has type
  Option α✝
but is expected to have type
  α✝
in the application
  pure (some x)
```
문제는 바깥쪽 {anchorName firstMonadOptionT}`pure` 호출에 대해 Lean이 잘못된 {anchorName firstMonadOptionT}`Monad` 인스턴스를 고른다는 것이다. {anchorName firstMonadOptionT}`bind`의 정의에서도 비슷한 오류가 난다. 한 가지 해결책은 타입을 명시해 Lean이 올바른 {anchorName MonadOptionTAnnots}`Monad` 인스턴스를 고르게 하는 것이다.

```anchor MonadOptionTAnnots
instance [Monad m] : Monad (OptionT m) where
  pure x := (pure (some x) : m (Option _))
  bind action next := (do
    match (← action) with
    | none => pure none
    | some v => next v : m (Option _))
```
이 방법으로 해결되기는 하지만 코드가 다소 번잡해진다.

다른 방법은 함수의 타입 시그니처를 단서로 Lean이 올바른 인스턴스를 고르게 하는 것이다. 사실 {anchorName OptionTStructure}`OptionT`를 다음과 같은 구조체로 정의할 수도 있었다.

```anchor OptionTStructure
structure OptionT (m : Type u → Type v) (α : Type u) : Type v where
  run : m (Option α)
```
이렇게 하면 생성자 {anchorName OptionTStructuredefs}`OptionT.mk`와 필드 접근 함수 {anchorName OptionTStructuredefs}`OptionT.run` 덕분에 타입 클래스 추론이 올바른 인스턴스를 찾으므로 문제가 해결된다. 다만 코드가 더 복잡해지고 이런 구조체 때문에 증명을 읽기 어려워질 수 있다. 두 방식의 장점을 살리려면 생성자 {anchorName OptionTStructuredefs}`OptionT.mk`와 필드 {anchorName OptionTStructuredefs}`OptionT.run`의 역할을 하면서도 처음의 직접적인 정의에 쓸 수 있는 함수를 정의하면 된다.

```anchor FakeStructOptionT
def OptionT.mk (x : m (Option α)) : OptionT m α := x

def OptionT.run (x : OptionT m α) : m (Option α) := x
```
두 함수 모두 입력을 그대로 반환하지만, {anchorName FakeStructOptionT}`OptionT`의 인터페이스를 제공하는 코드와 기저 모나드 {anchorName FakeStructOptionT}`m`의 인터페이스를 제공하는 코드의 경계를 드러낸다. 이 보조 함수들을 쓰면 {anchorName MonadOptionTFakeStruct}`Monad` 인스턴스의 정의가 더 읽기 쉬워진다.

```anchor MonadOptionTFakeStruct
instance [Monad m] : Monad (OptionT m) where
  pure x := OptionT.mk (pure (some x))
  bind action next := OptionT.mk do
    match ← action with
    | none => pure none
    | some v => next v
```
여기서 {anchorName FakeStructOptionT}`OptionT.mk`를 쓰면 그 인수는 {anchorName MonadOptionTFakeStruct}`m`의 인터페이스를 사용하는 코드라는 뜻이 분명해져 Lean이 올바른 {anchorName MonadOptionTFakeStruct}`Monad` 인스턴스를 선택할 수 있다.

모나드 인스턴스를 정의한 뒤에는 모나드 법칙을 지키는지 확인하는 것이 좋다. 먼저 {anchorTerm OptionTFirstLaw}`bind (pure v) f`와 {anchorTerm OptionTFirstLaw}`f v`가 같음을 보이자. 다음과 같이 계산한다.

```anchorEqSteps OptionTFirstLaw
bind (pure v) f
={ /-- `bind`와 `pure`의 정의를 펼친다. -/
   by simp [bind, pure, OptionT.mk]
}=
OptionT.mk do
  match ← pure (some v) with
  | none => pure none
  | some x => f x
={
/-- 중첩된 동작의 표기를 풀어 쓴다. -/
}=
OptionT.mk do
  let y ← pure (some v)
  match y with
  | none => pure none
  | some x => f x
={
/-- `do` 표기법을 풀어 쓴다. -/
by simp only [bind_pure, pure_bind]
}=
OptionT.mk
  (pure (some v) >>= fun y =>
    match y with
    | none => pure none
    | some x => f x)
={
  /-- `m`에 첫 번째 모나드 법칙을 적용한다. -/
  by simp [LawfulMonad.pure_bind (m := m)]
}=
OptionT.mk
  (match some v with
   | none => pure none
   | some x => f x)
={
/-- `match` 식을 축약한다. -/
}=
OptionT.mk (f v)
={
/-- `OptionT.mk`의 정의를 사용한다. -/
}=
f v
```

두 번째 법칙은 {anchorTerm OptionTSecondLaw}`bind w pure`와 {anchorName OptionTSecondLaw}`w`가 같다는 것이다. {anchorName OptionTSecondLaw}`bind`와 {anchorName OptionTSecondLaw}`pure`의 정의를 펼쳐 보면 다음과 같다.
```anchorTerm OptionTSecondLaw
OptionT.mk do
    match ← w with
    | none => pure none
    | some v => pure (some v)
```
이 패턴 매칭의 두 분기 모두 일치한 패턴을 그대로 {anchorName OptionTSecondLaw}`pure`로 감싸서 반환한다. 따라서 이 식은 {anchorTerm OptionTSecondLaw}`w >>= fun y => pure y`와 동등하다. 여기에 {anchorName OptionTFirstLaw}`m`의 두 번째 모나드 법칙을 적용하면 된다.

마지막 법칙은 {anchorTerm OptionTThirdLaw}`bind (bind v f) g`와 {anchorTerm OptionTThirdLaw}`bind v (fun x => bind (f x) g)`가 같다는 것이다. 마찬가지로 {anchorName OptionTThirdLaw}`bind`와 {anchorName OptionTSecondLaw}`pure`의 정의를 펼친 뒤 기저 모나드 {anchorName OptionTFirstLaw}`m`의 법칙을 이용해 확인할 수 있다.

## {lit}`Alternative` 인스턴스
%%%
tag := "OptionT-Alternative-instance"
%%%

{anchorName OptionTdef}`OptionT`를 편리하게 쓰는 방법 하나는 {anchorName AlternativeOptionT}`Alternative` 타입 클래스를 이용하는 것이다. 성공은 이미 {anchorName AlternativeOptionT}`pure`로 나타낸다. 여기에 {anchorName AlternativeOptionT}`Alternative`의 {anchorName AlternativeOptionT}`failure`와 {anchorName AlternativeOptionT}`orElse` 메서드를 더하면 여러 하위 프로그램 중 처음으로 성공한 결과를 반환하는 프로그램을 작성할 수 있다.

```anchor AlternativeOptionT
instance [Monad m] : Alternative (OptionT m) where
  failure := OptionT.mk (pure none)
  orElse x y := OptionT.mk do
    match ← x with
    | some result => pure (some result)
    | none => y ()
```


## 리프팅
%%%
tag := "OptionT-lifting"
%%%

{anchorName LiftOptionT}`m`의 작업을 {anchorTerm LiftOptionT}`OptionT m`로 올리려면 계산 결과를 {anchorName LiftOptionT}`some`으로 감싸기만 하면 된다.

```anchor LiftOptionT
instance [Monad m] : MonadLift m (OptionT m) where
  monadLift action := OptionT.mk do
    pure (some (← action))
```


# 예외
%%%
tag := "exceptions"
%%%

{anchorName ExceptT}`Except`를 모나드 변환기로 만든 형태는 {anchorName m}`Option`의 모나드 변환기와 무척 비슷하다. 타입이 {anchorTerm ExceptT}`m`{lit}` `{anchorTerm ExceptT}`α`인 모나드 작업에 {anchorName ExceptT}`ε` 타입의 예외를 추가하려면 {anchorName MonadExcept}`α`에 예외를 더해 {anchorTerm ExceptT}`m (Except ε α)` 타입을 만들면 된다.

```anchor ExceptT
def ExceptT (ε : Type u) (m : Type u → Type v) (α : Type u) : Type v :=
  m (Except ε α)
```
{anchorName OptionTdef}`OptionT`는 타입 검사기가 올바른 {anchorName MonadOptionTFakeStruct}`Monad` 인스턴스를 고르도록 {anchorName FakeStructOptionT}`OptionT.mk`와 {anchorName FakeStructOptionT}`OptionT.run` 함수를 제공한다. {anchorName ExceptTFakeStruct}`ExceptT`에도 같은 방법이 유용하다.

```anchor ExceptTFakeStruct
  def ExceptT.mk {ε α : Type u} (x : m (Except ε α)) : ExceptT ε m α := x

  def ExceptT.run {ε α : Type u} (x : ExceptT ε m α) : m (Except ε α) := x
```
{anchorName MonadExceptT}`ExceptT`의 {anchorName MonadExceptT}`Monad` 인스턴스도 {anchorName MonadOptionTFakeStruct}`OptionT`의 인스턴스와 매우 비슷하다. {anchorName MonadOptionTFakeStruct}`none` 대신 구체적인 오류값을 전파한다는 점만 다르다.

```anchor MonadExceptT
instance {ε : Type u} {m : Type u → Type v} [Monad m] :
    Monad (ExceptT ε m) where
  pure x := ExceptT.mk (pure (Except.ok x))
  bind result next := ExceptT.mk do
    match ← result with
    | .error e => pure (.error e)
    | .ok x => next x
```

{anchorName ExceptTFakeStruct}`ExceptT.mk`와 {anchorName ExceptTFakeStruct}`ExceptT.run`의 타입 시그니처에서 눈여겨볼 점이 있다. {anchorName ExceptTFakeStruct}`α`와 {anchorName ExceptTFakeStruct}`ε`의 유니버스 수준을 명시했다는 것이다. 명시하지 않으면 Lean은 두 타입에 서로 다른 다형 유니버스 변수를 써서 더 일반적인 시그니처를 생성한다. 하지만 {anchorName ExceptTFakeStruct}`ExceptT`의 정의에서는 두 타입을 모두 {anchorName ExceptTFakeStruct}`m`의 인수로 줄 수 있으므로 같은 유니버스에 속해야 한다. 이 차이 때문에 {anchorName MonadStateT}`Monad` 인스턴스를 정의할 때 유니버스 수준 제약을 만족하는 해를 찾지 못하는 문제가 생길 수 있다.

```anchor ExceptTNoUnis
def ExceptT.mk (x : m (Except ε α)) : ExceptT ε m α := x
```
```anchor MonadMissingUni
instance {ε : Type u} {m : Type u → Type v} [Monad m] :
    Monad (ExceptT ε m) where
  pure x := ExceptT.mk (pure (Except.ok x))
  bind result next := ExceptT.mk do
    match (← result) with
    | .error e => pure (.error e)
    | .ok x => next x
```
```anchorError MonadMissingUni
stuck at solving universe constraint
  max ?u.10439 ?u.10440 =?= u
while trying to unify
  ExceptT ε m β✝ : Type v
with
  ExceptT.{max ?u.10440 ?u.10439, v} ε m β✝ : Type v
```
이런 오류 메시지는 대개 유니버스 변수에 주어진 제약이 부족할 때 나온다. 원인을 찾기 까다롭지만, 먼저 한 정의에서는 같은 유니버스 변수를 여러 번 쓰고 다른 정의에서는 서로 다른 변수를 쓴 곳이 있는지 찾아보자.

{anchorName m}`Option`과 달리 {anchorName m}`Except` 데이터 타입은 보통 자료구조로 쓰지 않는다. {anchorName MonadExceptT}`Monad` 인스턴스와 함께 제어 구조로 쓴다. 따라서 기저 모나드 {anchorName ExceptTLiftExcept}`m`의 작업뿐 아니라 {anchorTerm ExceptTLiftExcept}`Except ε` 작업도 {anchorTerm ExceptTLiftExcept}`ExceptT ε m`로 올리는 것이 자연스럽다. {anchorName ExceptTLiftExcept}`Except` 작업에 있는 효과는 예외뿐이고 모나드 {anchorName ExceptTLiftExcept}`m`의 효과는 없으므로, {anchorName ExceptTLiftExcept}`m`의 {anchorName ExceptTLiftExcept}`pure`로 감싸서 {anchorName ExceptTLiftExcept}`ExceptT` 작업으로 올린다.

```anchor ExceptTLiftExcept
instance [Monad m] : MonadLift (Except ε) (ExceptT ε m) where
  monadLift action := ExceptT.mk (pure action)
```
{anchorName ExceptTLiftExcept}`m`의 작업에는 여기서 추가하는 예외가 없으므로 그 결과값은 {anchorName MonadExceptT}`Except.ok`로 감싸야 한다. {anchorName various}`Functor`가 {anchorName various}`Monad`의 상위 클래스라는 사실을 이용하면 된다. 어느 모나드 계산에서나 {anchorName various}`Functor.map`으로 그 결과에 함수를 적용할 수 있다.

```anchor ExceptTLiftM
instance [Monad m] : MonadLift m (ExceptT ε m) where
  monadLift action := ExceptT.mk (.ok <$> action)
```

## 예외를 위한 타입 클래스
%%%
tag := "exceptions-type-classes"
%%%

예외 처리의 기본 연산은 예외를 던지는 것과 예외에서 복구하는 것 두 가지다. 지금까지는 각각 {anchorName m}`Except`의 생성자와 패턴 매칭을 썼다. 하지만 이 방식에서는 예외를 쓰는 프로그램이 예외 처리 효과의 특정한 표현에 묶인다. 두 연산을 타입 클래스로 나타내면 예외를 던지고 잡을 수 있는 _어떤_ 모나드에서도 프로그램을 쓸 수 있다.

예외를 던지는 연산은 예외를 인수로 받아야 하고, 모나드 작업을 요구하는 어느 문맥에서나 쓸 수 있어야 한다. ‘어느 문맥에서나’라는 조건은 타입 {anchorTerm MonadExcept}`m α`로 나타낼 수 있다. 임의의 타입에 대해 값을 만들어 낼 방법은 없으므로 {anchorName MonadExcept}`throw`는 프로그램의 그 지점을 벗어나도록 제어 흐름을 바꾸는 일을 해야 한다. 예외를 잡는 연산은 임의의 모나드 작업과 처리 함수를 받는다. 처리 함수는 예외를 받아 원래 작업과 같은 타입의 작업으로 어떻게 복구할지 정한다.

```anchor MonadExcept
class MonadExcept (ε : outParam (Type u)) (m : Type v → Type w) where
  throw : ε → m α
  tryCatch : m α → (ε → m α) → m α
```

{anchorName MonadExcept}`MonadExcept`의 유니버스 수준은 {anchorName ExceptT}`ExceptT`와 다르다. {anchorName ExceptT}`ExceptT`에서는 {anchorName ExceptT}`ε`와 {anchorName ExceptT}`α`의 수준이 같지만 {anchorName MonadExcept}`MonadExcept`에는 이런 제약이 없다. {anchorName MonadExcept}`MonadExcept`는 예외값을 {anchorName MonadExcept}`m` 안에 넣지 않기 때문이다. 가장 일반적인 유니버스 시그니처에는 이 정의에서 {anchorName MonadExcept}`ε`와 {anchorName MonadExcept}`α`가 완전히 독립적이라는 사실이 드러난다. 이렇게 일반화하면 더 다양한 타입에 이 클래스의 인스턴스를 정의할 수 있다.

{anchorName MonadExcept}`MonadExcept`를 쓰는 예로 간단한 나눗셈 서비스를 만들어 보자. 프로그램은 두 부분으로 나눈다. 프런트엔드는 문자열 기반 사용자 인터페이스를 제공하고 오류를 처리한다. 백엔드는 실제 나눗셈을 한다. 둘 다 예외를 던질 수 있다. 프런트엔드에서는 입력 형식이 잘못되면, 백엔드에서는 0으로 나누려고 하면 예외를 던진다. 예외는 귀납적 타입으로 나타낸다.

```anchor ErrEx
inductive Err where
  | divByZero
  | notANumber : String → Err
```
백엔드는 나누는 수가 0인지 검사하고 나눌 수 있으면 나눗셈을 한다.

```anchor divBackend
def divBackend [Monad m] [MonadExcept Err m] (n k : Int) : m Int :=
  if k == 0 then
    throw .divByZero
  else pure (n / k)
```
프런트엔드의 보조 함수 {anchorName asNumber}`asNumber`는 넘겨받은 문자열이 수를 나타내지 않으면 예외를 던진다. 프런트엔드 전체는 입력을 {anchorName asNumber}`Int`로 변환해 백엔드를 호출하며, 예외가 발생하면 이해하기 쉬운 오류 메시지 문자열을 반환한다.

```anchor asNumber
def asNumber [Monad m] [MonadExcept Err m] (s : String) : m Int :=
  match s.toInt? with
  | none => throw (.notANumber s)
  | some i => pure i
```

```anchor divFrontend
def divFrontend [Monad m] [MonadExcept Err m] (n k : String) : m String :=
  tryCatch (do pure (toString (← divBackend (← asNumber n) (← asNumber k))))
    fun
      | .divByZero => pure "Division by zero!"
      | .notANumber s => pure s!"Not a number: \"{s}\""
```
예외를 던지고 잡는 일은 흔하므로 Lean에는 {anchorName divFrontendSugary}`MonadExcept`를 쓰는 전용 구문이 있다. {lit}`+`가 {anchorName various}`HAdd.hAdd`를 줄여 쓴 것이듯이 {kw}`try`와 {kw}`catch`는 {anchorName MonadExcept}`tryCatch` 메서드를 줄여 쓰는 구문이다.

```anchor divFrontendSugary
def divFrontend [Monad m] [MonadExcept Err m] (n k : String) : m String :=
  try
    pure (toString (← divBackend (← asNumber n) (← asNumber k)))
  catch
    | .divByZero => pure "Division by zero!"
    | .notANumber s => pure s!"Not a number: \"{s}\""
```

{anchorName m}`Except`와 {anchorName ExceptT}`ExceptT` 이외에도 얼핏 보기에는 예외와 관계없어 보이는 타입에 유용한 {anchorName MonadExcept}`MonadExcept` 인스턴스가 있다. 예를 들어 {anchorName m}`Option`의 실패는 아무 데이터도 담지 않은 예외를 던지는 것으로 볼 수 있다. 그래서 {anchorTerm OptionExcept}`MonadExcept Unit Option` 인스턴스가 있고, 덕분에 {anchorName m}`Option`에서도 {kw}`try`{lit}` ...`{kw}`catch`{lit}` ...` 구문을 쓸 수 있다.

# 상태
%%%
tag := "state-monad"
%%%

모나드에 변경 가능한 상태를 추가하려면 각 모나드 작업이 초기 상태를 인수로 받아 결과와 함께 최종 상태를 반환하게 하면 된다. 상태 모나드의 바인드 연산자는 한 작업의 최종 상태를 다음 작업의 인수로 넘겨 프로그램 전체에 상태를 전달한다. 이 패턴도 모나드 변환기로 표현할 수 있다.

```anchor DefStateT
def StateT (σ : Type u)
    (m : Type u → Type v) (α : Type u) : Type (max u v) :=
  σ → m (α × σ)
```


이번에도 모나드 인스턴스는 {anchorName State (module := Examples.Monads)}`State`의 인스턴스와 매우 비슷하다. 입력 상태와 출력 상태를 전달하고 반환하는 일을 순수 코드 대신 기저 모나드 안에서 한다는 점만 다르다.

```anchor MonadStateT
instance [Monad m] : Monad (StateT σ m) where
  pure x := fun s => pure (x, s)
  bind result next := fun s => do
    let (v, s') ← result s
    next v s'
```

대응하는 타입 클래스에는 {anchorName MonadState}`get`과 {anchorName MonadState}`set` 메서드가 있다. {anchorName MonadState}`get`과 {anchorName MonadState}`set`의 단점은 상태를 갱신할 때 실수로 엉뚱한 상태를 {anchorName MonadState}`set`하기 쉽다는 것이다. 어떤 프로그램은 현재 상태를 읽고 수정한 뒤 갱신한 상태를 저장하는 식으로 작성하는 것이 자연스럽기 때문이다. 예를 들어 다음 프로그램은 알파벳으로 이루어진 문자열에서 발음 구별 기호가 없는 영어 모음과 자음의 수를 센다.

```anchor countLetters
structure LetterCounts where
  vowels : Nat
  consonants : Nat
deriving Repr

inductive Err where
  | notALetter : Char → Err
deriving Repr

def vowels :=
  let lowerVowels := "aeiuoy"
  lowerVowels ++ lowerVowels.map (·.toUpper)

def consonants :=
  let lowerConsonants := "bcdfghjklmnpqrstvwxz"
  lowerConsonants ++ lowerConsonants.map (·.toUpper )

def countLetters (str : String) : StateT LetterCounts (Except Err) Unit :=
  let rec loop (chars : List Char) := do
    match chars with
    | [] => pure ()
    | c :: cs =>
      let st ← get
      let st' ←
        if c.isAlpha then
          if vowels.contains c then
            pure {st with vowels := st.vowels + 1}
          else if consonants.contains c then
            pure {st with consonants := st.consonants + 1}
          else -- modified or non-English letter
            pure st
        else throw (.notALetter c)
      set st'
      loop cs
  loop str.toList
```
{anchorTerm countLetters}`set st'`를 써야 할 자리에 {lit}`set st`를 쓰기 쉽다. 큰 프로그램에서는 이런 실수가 원인을 찾기 어려운 버그로 이어질 수 있다.

{anchorName countLetters}`get` 호출을 중첩 작업으로 쓰면 이 문제는 해결되지만 비슷한 문제를 모두 해결할 수는 없다. 예를 들어 구조체의 두 필드값을 이용해 또 다른 필드를 갱신하려면 {anchorName countLetters}`get`을 두 번 별도의 중첩 작업으로 호출해야 한다. Lean 컴파일러의 일부 최적화는 어떤 값에 대한 참조가 하나뿐일 때만 효과가 있으므로 상태에 대한 참조를 복제하면 코드가 크게 느려질 수도 있다. 함수를 이용해 상태를 변환하는 {anchorName countLettersModify}`modify`를 쓰면 잠재적인 성능 문제와 버그를 모두 피할 수 있다.

```anchor countLettersModify
def countLetters (str : String) : StateT LetterCounts (Except Err) Unit :=
  let rec loop (chars : List Char) := do
    match chars with
    | [] => pure ()
    | c :: cs =>
      if c.isAlpha then
        if vowels.contains c then
          modify fun st => {st with vowels := st.vowels + 1}
        else if consonants.contains c then
          modify fun st => {st with consonants := st.consonants + 1}
        else -- modified or non-English letter
          pure ()
      else throw (.notALetter c)
      loop cs
  loop str.toList
```
타입 클래스에는 {anchorName modify}`modify`와 비슷한 {anchorName modify}`modifyGet`이라는 함수가 있다. 이 함수를 쓰면 하나의 함수로 반환값을 계산하면서 이전 상태를 새 상태로 바꿀 수 있다. 넘겨주는 함수는 첫 번째 원소가 반환값이고 두 번째 원소가 새 상태인 쌍을 반환한다. {anchorName modify}`modify`는 {anchorName modify}`modifyGet`에 쓰이는 쌍에서 반환값 자리에 {anchorName modify}`Unit`의 생성자를 넣는다.

```anchor modify
def modify [MonadState σ m] (f : σ → σ) : m Unit :=
  modifyGet fun s => ((), f s)
```

{anchorName MonadState}`MonadState`의 정의는 다음과 같다.

```anchor MonadState
class MonadState (σ : outParam (Type u)) (m : Type u → Type v) :
    Type (max (u+1) v) where
  get : m σ
  set : σ → m PUnit
  modifyGet : (σ → α × σ) → m α
```
{anchorName MonadState}`PUnit`은 {anchorName modify}`Unit`에 유니버스 다형성을 더한 타입이다. 따라서 {anchorTerm MonadState}`Type`에만 속하는 대신 {anchorTerm MonadState}`Type u`에 속할 수 있다. {anchorName MonadState}`get`과 {anchorName MonadState}`set`으로 {anchorName MonadState}`modifyGet`의 기본 구현을 제공할 수도 있지만 그러면 애초에 {anchorName MonadState}`modifyGet`를 유용하게 해 주는 최적화를 적용할 수 없어 메서드를 따로 두는 의미가 사라진다.

# {lit}`Of` 클래스와 {lit}`The` 함수
%%%
tag := "of-and-the"
%%%

지금까지 다룬 모나드 타입 클래스에서 {anchorName MonadExcept}`MonadExcept`의 예외 타입이나 {anchorName MonadState}`MonadState`의 상태 타입처럼 부가 정보가 필요하면 그 타입을 출력 매개변수로 삼았다. 간단한 프로그램에서는 대체로 편리하다. {anchorName MonadStateT}`StateT`, {anchorName m}`ReaderT`, {anchorName ExceptT}`ExceptT`를 한 번씩 조합한 모나드는 상태 타입, 환경 타입, 예외 타입이 하나씩뿐이기 때문이다. 그러나 모나드가 복잡해지면 상태나 오류의 타입이 여러 개일 수 있다. 이때 출력 매개변수를 쓰면 같은 {kw}`do` 블록에서 두 상태를 각각 지정해 쓸 수 없다.

이런 경우를 위해 부가 정보를 출력 매개변수로 삼지 않는 타입 클래스도 있다. 이 버전들의 이름에는 {lit}`Of`가 붙는다. 예를 들어 {anchorName getTheType}`MonadStateOf`는 {anchorName MonadState}`MonadState`와 비슷하지만 {anchorName MonadState}`outParam` 지정자가 없다.

이 클래스들은 상태, 환경, 예외의 타입에 {anchorName MonadState}`outParam` 대신 {anchorName various}`semiOutParam`을 쓴다. {anchorName MonadState}`outParam`처럼 {anchorName various}`semiOutParam`도 Lean이 인스턴스 탐색을 시작하기 전에 값이 정해져 있을 필요가 없다. 하지만 중요한 차이가 있다. 탐색 중에는 {anchorName MonadState}`outParam`을 무시하므로 이는 말 그대로 출력이다. 탐색 전에 {anchorName MonadState}`outParam` 값이 알려져 있어도 Lean은 탐색 결과가 이미 알던 값과 같은지만 검사한다. 반면 탐색 전에 값이 알려진 {anchorName various}`semiOutParam`은 입력 매개변수처럼 후보를 좁히는 데 쓸 수 있다.

상태 모나드에서 상태 타입이 {anchorName MonadState}`outParam`이면 한 모나드에는 많아야 하나의 상태 타입만 있을 수 있다. 더 많은 상황에서 상태 타입을 추론할 수 있어 편리하지만, {anchorName countLetters}`StateT`를 여러 번 적용한 모나드에는 쓸 만한 {anchorName modify}`MonadState` 인스턴스를 제공하기 어렵다는 단점도 있다. {anchorName modifyTheType}`MonadStateOf`를 쓰면 상태 타입이 알려져 있을 때 Lean이 이를 고려해 인스턴스를 고르므로 한 모나드가 여러 타입의 상태를 제공할 수 있다. 다만 상태 타입을 충분히 명시하지 않으면 의도와 다른 인스턴스를 고를 수 있어 오류 메시지를 이해하기 어려울 때도 있다.

마찬가지로 부가 정보의 타입을 암시적 인수가 아닌 _명시적_ 인수로 받는 메서드도 있다. {anchorName modifyTheType}`MonadStateOf`에는 다음 타입의 {anchorTerm getTheType}`getThe`가 있고
```anchorTerm getTheType
(σ : Type u) → {m : Type u → Type v} → [MonadStateOf σ m] → m σ
```
다음 타입의 {anchorTerm modifyTheType}`modifyThe`도 있다.
```anchorTerm modifyTheType
(σ : Type u) → {m : Type u → Type v} → [MonadStateOf σ m] → (σ → σ) → m PUnit
```
{lit}`setThe`는 없다. 새 상태의 타입만으로 바깥쪽의 어떤 상태 모나드 변환기를 쓸지 결정할 수 있기 때문이다.

Lean 표준 라이브러리는 이름에 {lit}`Of`가 없는 클래스의 인스턴스를 {lit}`Of`가 붙은 버전의 인스턴스로 정의한다. 따라서 {lit}`Of`가 붙은 버전만 구현하면 양쪽 구현을 모두 얻는다. 보통은 {lit}`Of`가 붙은 버전을 구현한 뒤 프로그램 자체는 {lit}`Of`가 없는 클래스로 작성하는 편이 좋다. 출력 매개변수가 불편해질 때 {lit}`Of`가 붙은 버전으로 바꾸면 된다.

# 변환기와 {lit}`Id`
%%%
tag := "transformers-and-Id"
%%%

항등 모나드 {anchorName various}`Id`는 아무 효과도 없는 모나드다. 모나드를 요구하지만 실제로는 효과가 필요 없는 문맥에서 쓴다. {anchorName various}`Id`의 또 다른 용도는 모나드 변환기 스택의 바닥이 되는 것이다. 예를 들어 {anchorTerm StateTDoubleB}`StateT σ Id`는 {anchorTerm set (module:=Examples.Monads)}`State σ`와 똑같이 동작한다.


# 연습문제
%%%
tag := "monad-transformer-exercises"
%%%

## 모나드 법칙
%%%
tag := "Functional-Programming-in-Lean--Monad-Transformers--A-Monad-Construction-Kit--Exercises--Monad-Contract"
%%%

종이와 연필로 이 절에 나온 각 모나드 변환기가 모나드 변환기 법칙을 만족하는지 확인하라.

## 로그 기록 변환기
%%%
tag := "Functional-Programming-in-Lean--Monad-Transformers--A-Monad-Construction-Kit--Exercises--Logging-Transformer"
%%%

{anchorName WithLog (module:=Examples.Monads)}`WithLog`를 모나드 변환기로 정의하라. 대응하는 타입 클래스 {lit}`MonadWithLog`도 정의하고, 로그 기록과 예외를 결합하는 프로그램을 작성하라.

## 파일 수 세기
%%%
tag := "Functional-Programming-in-Lean--Monad-Transformers--A-Monad-Construction-Kit--Exercises--Counting-Files"
%%%

{lit}`doug`의 모나드에 {anchorName MonadStateT}`StateT`를 추가해 방문한 디렉터리 수와 파일 수를 세도록 수정하라. 실행이 끝나면 다음과 비슷한 보고서를 표시해야 한다.
```
  Viewed 38 files in 5 directories.
```
