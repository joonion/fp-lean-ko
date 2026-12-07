module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad"

#doc (Manual) "애플리커티브 펑터" =>
%%%
file := "Applicative-Functors"
tag := "applicative"
%%%

_애플리커티브 펑터_는 {anchorName ApplicativeOption}`pure`와 {anchorName ApplicativeOption}`seq`이라는 연산을 추가로 제공하는 펑터다. {anchorName ApplicativeOption}`pure`는 {anchorName ApplicativeLaws}`Monad`에서 쓰는 연산과 같다. 실제로 {anchorName ApplicativeLaws}`Monad`가 {anchorName ApplicativeOption}`Applicative`를 상속하기 때문이다. {anchorName ApplicativeOption}`seq`는 {anchorName FunctorNames}`map`과 마찬가지로 함수를 써서 데이터 타입 안의 값을 변환한다. 다만 {anchorName ApplicativeOption}`seq`에서는 함수 자체도 그 데이터 타입에 들어 있다. 타입을 보면 {anchorTerm seqType}`f (α → β) → (Unit → f α) → f β`이다. 함수가 타입 {anchorName seqType}`f` 안에 있으므로 {anchorName ApplicativeOption}`Applicative` 인스턴스는 함수를 어떻게 적용할지 결정할 수 있다. 이에 비해 {anchorName FunctorNames}`Functor.map`은 함수를 무조건 적용한다. 두 번째 인수의 타입이 {anchorTerm seqType}`Unit →`로 시작하는 이유는 함수를 적용할 일이 없을 때 {anchorName ApplicativeOption}`seq`가 그 자리에서 계산을 끝낼 수 있게 하기 위해서다.

이렇게 계산을 일찍 끝낼 수 있으면 어떤 점이 좋은지 {anchorTerm ApplicativeOption}`Applicative Option` 인스턴스를 보면 알 수 있다.

```anchor ApplicativeOption
instance : Applicative Option where
  pure x := .some x
  seq f x :=
    match f with
    | none => none
    | some g => g <$> x ()
```
여기서는 {anchorName ApplicativeOption}`seq`가 적용할 함수가 없으면 인수도 계산할 필요가 없으므로 {anchorName ApplicativeOption}`x`를 아예 호출하지 않는다. {anchorName ApplicativeExcept}`Except`의 {anchorName ApplicativeExcept}`Applicative` 인스턴스도 같은 원리로 동작한다.

```anchor ApplicativeExcept
instance : Applicative (Except ε) where
  pure x := .ok x
  seq f x :=
    match f with
    | .error e => .error e
    | .ok g => g <$> x ()
```
계산을 일찍 끝낼지는 함수 자체가 아니라 함수를 _둘러싼_ {anchorName AlternativeOption}`Option`이나 {anchorName ApplicativeExcept}`Except`의 구조만 보고 결정한다.

모나드는 문장을 차례로 실행한다는 개념을 순수 함수형 언어에서 표현하는 방법으로 볼 수 있다. 한 문장의 결과에 따라 뒤에서 실행할 문장이 달라질 수 있다. {anchorName bindType}`bind`의 타입 {anchorTerm bindType}`m α → (α → m β) → m β`에 그 특징이 드러난다. 첫 문장의 결과값이 다음에 실행할 문장을 계산하는 함수의 입력이 된다. {anchorName bindType}`bind`를 잇달아 쓰면 명령형 언어에서 문장을 차례로 실행하는 것과 비슷하다. {anchorName bindType}`bind`만으로도 조건문이나 반복문 같은 제어 구조를 구현할 수 있다.

이 비유를 이어 가면 {anchorName ApplicativeId}`Applicative`는 부수 효과가 있는 언어에서의 함수 적용에 해당한다. Kotlin이나 C#에서는 함수의 인수를 왼쪽에서 오른쪽으로 평가한다. 앞선 인수의 부수 효과도 뒤따르는 인수의 부수 효과보다 먼저 일어난다. 하지만 함수만으로는 인수의 구체적인 _값_에 따라 나머지 인수의 평가를 건너뛰는 연산자를 직접 정의할 수 없다.

보통은 {anchorName ApplicativeExtendsFunctorOne}`seq`를 직접 호출하지 않고 {lit}`<*>` 연산자를 쓴다. 이 연산자가 두 번째 인수를 {lit}`fun () => ...`로 감싸 주므로 호출하는 코드가 간결해진다. 즉 {anchorTerm seqSugar}`E1 <*> E2`는 {anchorTerm seqSugar}`Seq.seq E1 (fun () => E2)`를 짧게 쓴 구문이다.


{anchorName ApplicativeExtendsFunctorOne}`seq`에 인수를 여러 개 넘길 수 있는 것은 Lean에서 인수가 여럿인 함수가 실제로는 인수 하나를 받아 나머지 인수를 기다리는 함수를 반환하기 때문이다. 즉 {anchorName ApplicativeExtendsFunctorOne}`seq`의 첫 번째 인수 안에 여러 인수를 기다리는 함수가 들어 있다면 {anchorName ApplicativeExtendsFunctorOne}`seq`의 결과 안에는 나머지 인수를 기다리는 함수가 들어 있다. 예를 들어 {anchorTerm somePlus}`some Plus.plus`의 타입은 {anchorTerm somePlus}`Option (Nat → Nat → Nat)`일 수 있다. 인수를 하나 넘긴 {anchorTerm somePlusFour}`some Plus.plus <*> some 4`의 타입은 {anchorTerm somePlusFour}`Option (Nat → Nat)`이다. 이 결과에 다시 {anchorName ApplicativeExtendsFunctorOne}`seq`를 쓸 수 있으므로 {anchorTerm somePlusFourSeven}`some Plus.plus <*> some 4 <*> some 7`의 타입은 {anchorTerm somePlusFourSeven}`Option Nat`이다.

모든 펑터가 애플리커티브 펑터인 것은 아니다. 다음 {anchorName Pair}`Pair`는 내장 곱 타입 {anchorName names}`Prod`와 비슷하다.

```anchor Pair
structure Pair (α β : Type) : Type where
  first : α
  second : β
```
{anchorName ApplicativeExcept}`Except`처럼 {anchorTerm PairType}`Pair`의 타입은 {anchorTerm PairType}`Type → Type → Type`이다. 따라서 {anchorTerm FunctorPair}`Pair α`의 타입은 {anchorTerm PairType}`Type → Type`이고, 다음과 같이 {anchorName FunctorPair}`Functor` 인스턴스를 정의할 수 있다.

```anchor FunctorPair
instance : Functor (Pair α) where
  map f x := ⟨x.first, f x.second⟩
```
이 인스턴스는 {anchorName FunctorPair}`Functor` 법칙을 만족한다.

확인할 성질은 {anchorEvalStep checkPairMapId 0}`id <$> Pair.mk x y`{lit}` = `{anchorEvalStep checkPairMapId 2}`Pair.mk x y`와 {anchorEvalStep checkPairMapComp1 0}`f <$> g <$> Pair.mk x y`{lit}` = `{anchorEvalStep checkPairMapComp2 0}`(f ∘ g) <$> Pair.mk x y`이다. 첫 번째 등식은 좌변을 한 단계씩 평가해 우변이 나오는지 보면 된다.
```anchorEvalSteps checkPairMapId
id <$> Pair.mk x y
===>
Pair.mk x (id y)
===>
Pair.mk x y
```
두 번째 등식은 양변을 각각 한 단계씩 평가해 같은 결과가 나오는지 확인하면 된다.
```anchorEvalSteps checkPairMapComp1
f <$> g <$> Pair.mk x y
===>
f <$> Pair.mk x (g y)
===>
Pair.mk x (f (g y))
```
```anchorEvalSteps checkPairMapComp2
(f ∘ g) <$> Pair.mk x y
===>
Pair.mk x ((f ∘ g) y)
===>
Pair.mk x (f (g y))
```

그런데 {anchorName ApplicativeExcept}`Applicative` 인스턴스는 이렇게 쉽게 정의할 수 없다. 우선 {anchorName Pairpure (show := pure)}`Pair.pure`를 정의해야 한다.
```anchor Pairpure
def Pair.pure (x : β) : Pair α β := _
```
```anchorError Pairpure
don't know how to synthesize placeholder
context:
β α : Type
x : β
⊢ Pair α β
```
현재 범위에는 {anchorName Pairpure2}`β` 타입의 값 {anchorName Pairpure2}`x`가 있다. 밑줄에 표시된 오류 메시지를 보면 다음 단계로 {anchorName Pairpure2}`Pair.mk` 생성자를 써 볼 만하다.
```anchor Pairpure2
def Pair.pure (x : β) : Pair α β := Pair.mk _ x
```
```anchorError Pairpure2
don't know how to synthesize placeholder for argument `first`
context:
β α : Type
x : β
⊢ α
```
문제는 {anchorName Pairpure2}`α` 타입의 값이 없다는 것이다. {anchorTerm ApplicativePair}`Applicative (Pair α)` 인스턴스를 정의하려면 {anchorName Pairpure2 (show := pure)}`Pair.pure`가 _가능한 모든 타입_ {anchorName Pairpure2}`α`에 대해 동작해야 하므로 이 정의는 불가능하다. 호출하는 쪽에서 {anchorName Pairpure2}`α`로 값이 하나도 없는 {anchorName ApplicativePair}`Empty`를 고를 수도 있기 때문이다.

# 모나드가 아닌 애플리커티브 펑터
%%%
tag := "validate"
%%%

양식에 입력한 값을 검사할 때는 오류를 한 번에 하나씩 알리기보다 여러 개를 한꺼번에 알려 주는 편이 좋다. 그래야 사용자가 필드 하나를 고칠 때마다 또 다른 오류에 시달리지 않고, 컴퓨터가 요구하는 조건을 한눈에 파악할 수 있다.

어떤 함수가 사용자 입력을 검증한다는 사실은 그 함수의 타입에 드러나는 것이 바람직하다. 반환 타입도 구체적이어야 한다. 예를 들어 텍스트 상자에 수가 들어 있는지 검사했다면 실제로 수 타입의 값을 반환해야 한다. 입력이 검증을 통과하지 못했을 때 예외를 던질 수도 있다. 다만 예외에는 큰 단점이 있다. 첫 오류에서 프로그램이 끝나므로 여러 오류를 모아 목록으로 만들 수 없다.

오류 목록을 모았다가 목록이 비어 있지 않으면 실패를 반환하는 흔한 설계에도 문제가 있다. 입력 데이터의 각 부분을 검사하는 {kw}`if` 문을 길게 중첩하면 유지하기 어렵고 오류 메시지 한두 개쯤 빠뜨리기도 쉽다. 검증을 거친 새 값을 반환하면서 오류 메시지를 자동으로 추적해 모아 주는 API가 있다면 좋을 것이다.

{anchorName Validate}`Validate`라는 애플리커티브 펑터로 이런 API를 구현할 수 있다. {anchorName ApplicativeExcept}`Except` 모나드처럼 {anchorName Validate}`Validate`로도 검증한 데이터의 특성을 정확하게 나타내는 새 값을 만들 수 있다. 여기에 더해 {anchorName ApplicativeExcept}`Except`와 달리 여러 오류를 모을 수 있고, 오류 목록이 비었는지 확인하는 일을 빠뜨릴 염려도 없다.

## 사용자 입력
%%%
tag := "user-input"
%%%
사용자 입력을 나타내는 예로 다음 구조체를 살펴보자.

```anchor RawInput
structure RawInput where
  name : String
  birthYear : String
```
구현할 업무 규칙은 다음과 같다.
 1. 이름은 비어 있으면 안 된다.
 2. 출생 연도는 음이 아닌 수여야 한다.
 3. 출생 연도는 1900년보다 뒤여야 하고 양식을 검증하는 해를 넘을 수 없다.

이 조건을 데이터 타입으로 표현하려면 _서브타입_(subtype)이라는 기능이 하나 더 필요하다. 이 도구를 갖추면 애플리커티브 펑터로 오류를 추적하는 검증 체계를 작성하고 그 안에서 각 규칙을 구현할 수 있다.

## 서브타입
%%%
tag := "subtypes"
%%%

이 조건들은 Lean의 {anchorName Subtype}`Subtype`이라는 타입을 쓰면 쉽게 나타낼 수 있다.

```anchor Subtype
structure Subtype {α : Type} (p : α → Prop) where
  val : α
  property : p val
```
이 구조체에는 타입 매개변수가 두 개 있다. 데이터의 타입 {anchorName Subtype}`α`는 암시적 매개변수이고 {anchorName Subtype}`α`에 대한 술어 {anchorName Subtype}`p`는 명시적 매개변수다. _술어_는 변수가 들어 있는 논리식으로, 변수 자리에 값을 넣으면 하나의 명제가 된다. 인덱스가 조회 범위 안에 있다는 것이 무슨 뜻인지 정하는 {ref "overloading-indexing"}[{moduleName}`GetElem`의 매개변수]가 그 예다. {anchorName Subtype}`Subtype`에서 술어는 {anchorName Subtype}`α`의 값 중 그 술어가 성립하는 값만 골라낸다. 구조체의 첫 필드는 {anchorName Subtype}`α` 타입의 값이고, 둘째 필드는 그 값이 술어 {anchorName Subtype}`p`를 만족한다는 증거다. Lean에는 {anchorName Subtype}`Subtype`를 위한 전용 구문이 있다. {anchorName Subtype}`p`의 타입이 {anchorTerm Subtype}`α → Prop`이면 타입 {anchorTerm subtypeSugarIn}`Subtype p`를 {anchorTerm subtypeSugar}`{x : α // p x}`로 쓸 수 있다. 타입 {anchorName Subtype}`α`를 자동으로 추론할 수 있을 때는 {anchorTerm subtypeSugar2}`{x // p x}`로 줄여도 된다.

{ref "positive-numbers"}[귀납적 타입으로 양수를 표현하는 방법]은 명확하고 프로그래밍하기도 쉽지만 중요한 단점이 있다. Lean 프로그램에서 보면 {anchorName names}`Nat`와 {anchorName names}`Int`는 보통의 귀납적 타입처럼 생겼지만 컴파일러는 이들을 특별하게 취급해 빠른 임의 정밀도 수치 연산 라이브러리로 구현한다. 사용자가 추가로 정의한 타입에는 이런 처리가 적용되지 않는다. 하지만 {anchorName names}`Nat`에서 0을 제외한 서브타입을 쓰면 컴파일 시점에 0을 배제하면서도 효율적인 표현을 그대로 쓸 수 있다.

```anchor FastPos
def FastPos : Type := {x : Nat // x > 0}
```

이 빠른 양수 타입에서도 가장 작은 수는 1이다. 이제는 귀납적 타입의 생성자 대신 꺾쇠괄호로 구조체 값을 만든다. 첫 번째 인수는 바탕이 되는 {anchorName FastPos}`Nat` 값이고, 두 번째 인수는 그 {anchorName FastPos}`Nat` 값이 0보다 크다는 증거다.

```anchor one
def one : FastPos := ⟨1, by decide⟩
```
명제 {anchorTerm onep}`1 > 0`은 결정 가능하므로 {tactic}`decide` 택틱으로 필요한 증거를 만들 수 있다. {anchorName OfNatFastPos}`OfNat` 인스턴스는 {anchorName Pos (module:=Examples.Classes)}`Pos`의 인스턴스와 무척 비슷하지만, 짧은 택틱 증명으로 {lit}`n + 1 > 0`의 증거를 제공한다.

```anchor OfNatFastPos
instance : OfNat FastPos (n + 1) where
  ofNat := ⟨n + 1, by simp⟩
```
여기서 {tactic}`simp`를 쓰는 이유는 {tactic}`decide`에는 구체적인 값이 필요한데 증명할 명제가 {anchorTerm OfNatFastPosp}`n + 1 > 0`이기 때문이다.

서브타입은 양날의 검이다. 검증 규칙을 효율적으로 표현할 수 있지만 그 규칙을 지킬 책임이 라이브러리 사용자에게 넘어간다. 사용자가 중요한 불변 조건을 어기지 않는다는 것을 _증명_해야 하는 것이다. 보통은 라이브러리 내부에서 서브타입을 쓰고 필요한 증명도 내부에서 처리하는 편이 좋다. 사용자에게는 모든 불변 조건을 자동으로 보장하는 API를 제공한다.

{anchorName NatFastPosRemarks}`α` 타입의 값이 서브타입 {anchorTerm NatFastPosRemarks}`{x : α // p x}`에 속하는지 검사하려면 보통 명제 {anchorTerm NatFastPosRemarks}`p x`가 결정 가능해야 한다. {ref "equality-and-ordering"}[동등성과 순서를 다룬 절]에서 결정 가능한 명제를 {kw}`if`와 함께 쓰는 방법을 살펴보았다. {kw}`if`에 결정 가능한 명제를 쓸 때는 이름도 붙일 수 있다. {kw}`then` 분기에서는 그 이름이 명제가 참이라는 증거에 바인딩되고, {kw}`else` 분기에서는 거짓이라는 증거에 바인딩된다. 주어진 {anchorName NatFastPos}`Nat` 값이 양수인지 검사할 때 이 기능이 유용하다.

```anchor NatFastPos
def Nat.asFastPos? (n : Nat) : Option FastPos :=
  if h : n > 0 then
    some ⟨n, h⟩
  else none
```
{kw}`then` 분기에서 {anchorName NatFastPos}`h`는 {anchorTerm NatFastPos}`n > 0`의 증거에 바인딩되므로 이 증거를 {anchorName Subtype}`Subtype` 생성자의 두 번째 인수로 쓸 수 있다.


## 검증을 거친 입력
%%%
tag := "validated-input"
%%%

검증을 거친 사용자 입력은 여러 기법을 써서 업무 규칙을 표현하는 구조체다.
 * 구조체 타입 자체에 검증한 연도를 기록한다. 따라서 {anchorTerm CheckedInputEx}`CheckedInput 2019`와 {anchorTerm CheckedInputEx}`CheckedInput 2020`은 다른 타입이다.
 * 출생 연도는 {anchorName CheckedInput}`String` 대신 {anchorName CheckedInput}`Nat`로 표현한다.
 * 이름과 출생 연도 필드에 허용할 값은 서브타입으로 제한한다.

```anchor CheckedInput
structure CheckedInput (thisYear : Nat) : Type where
  name : {n : String // n ≠ ""}
  birthYear : {y : Nat // y > 1900 ∧ y ≤ thisYear}
```

:::paragraph
입력 검증기는 현재 연도와 {anchorName RawInput}`RawInput` 값을 인수로 받아, 검증한 입력이나 하나 이상의 검증 오류를 반환해야 한다. 이를 {anchorName Validate}`Validate` 타입으로 나타낸다.
```anchor Validate
inductive Validate (ε α : Type) : Type where
  | ok : α → Validate ε α
  | errors : NonEmptyList ε → Validate ε α
```
{anchorName ApplicativeExcept}`Except`와 무척 비슷하다. 유일한 차이는 {anchorName Validate}`errors` 생성자가 오류를 여러 개 담을 수 있다는 점이다.
:::

{anchorName Validate}`Validate`는 펑터다. 함수를 매핑하면 {anchorName ApplicativeExcept}`Except`의 {anchorName FunctorValidate}`Functor` 인스턴스에서처럼 성공한 값이 있을 때 그 값을 변환한다.

```anchor FunctorValidate
instance : Functor (Validate ε) where
  map f
   | .ok x => .ok (f x)
   | .errors errs => .errors errs
```

{anchorName ApplicativeValidate}`Validate`의 {anchorName ApplicativeValidate}`Applicative` 인스턴스는 {anchorName ApplicativeExcept}`Except`의 인스턴스와 중요한 차이가 있다. {anchorName ApplicativeExcept}`Except`는 처음 만난 오류에서 계산을 끝내지만 {anchorName ApplicativeValidate}`Validate`는 함수 쪽과 인수 쪽 _양쪽 모두_에서 오류를 빠짐없이 모은다.

```anchor ApplicativeValidate
instance : Applicative (Validate ε) where
  pure := .ok
  seq f x :=
    match f with
    | .ok g => g <$> (x ())
    | .errors errs =>
      match x () with
      | .ok _ => .errors errs
      | .errors errs' => .errors (errs ++ errs')
```

:::paragraph
{anchorName ApplicativeValidate}`.errors`와 {anchorName Validate}`NonEmptyList` 생성자를 함께 쓰면 코드가 조금 길어진다. {anchorName reportError}`reportError` 같은 보조 함수를 두면 코드를 더 쉽게 읽을 수 있다. 이 응용 프로그램에서는 필드 이름과 메시지를 쌍으로 묶어 오류를 보고한다.

```anchor Field
def Field := String
```

```anchor reportError
def reportError (f : Field) (msg : String) : Validate (Field × String) α :=
  .errors { head := (f, msg), tail := [] }
```
:::

{anchorName ApplicativeValidate}`Validate`의 {anchorName ApplicativeValidate}`Applicative` 인스턴스가 있으므로 각 필드를 검사하는 절차를 독립적으로 작성한 다음 조합할 수 있다. 이름을 검사할 때는 문자열이 비어 있지 않은지 확인하고, 그 증거를 {anchorName Subtype}`Subtype`에 담아 반환한다. 여기서는 증거에 이름을 붙이는 {kw}`if` 구문을 쓴다.

```anchor checkName
def checkName (name : String) :
    Validate (Field × String) {n : String // n ≠ ""} :=
  if h : name = "" then
    reportError "name" "Required"
  else pure ⟨name, h⟩
```
{kw}`then` 분기에서는 {anchorName checkName}`h`가 {anchorTerm checkName}`name = ""`라는 증거에 바인딩되고 {kw}`else` 분기에서는 {lit}`¬name = ""`라는 증거에 바인딩된다.

물론 어떤 검사가 실패하면 다른 검사를 할 수 없을 때도 있다. 예를 들어 사용자가 착각해서 출생 연도 필드에 수 대신 {anchorTerm checkDavidSyzygy}`"syzygy"`라는 단어를 썼다면, 그 값이 1900보다 큰지 검사해도 소용이 없다. 허용 범위에 드는지 검사하려면 먼저 필드에 실제로 수가 들어 있는지 확인해야 한다. 이 관계는 {anchorName ValidateAndThen (show := andThen)}`Validate.andThen` 함수로 표현할 수 있다.

```anchor ValidateAndThen
def Validate.andThen (val : Validate ε α)
    (next : α → Validate ε β) : Validate ε β :=
  match val with
  | .errors errs => .errors errs
  | .ok x => next x
```
이 함수는 타입 시그니처만 보면 {anchorTerm bindType}`Monad` 인스턴스의 {anchorName bindType}`bind`로 쓸 수 있지만, 그렇게 하지 않는 데에는 이유가 있다. 그 이유는 {ref "additional-stipulations"}[{anchorName ApplicativeExcept}`Applicative` 법칙을 다루는 절]에서 살펴본다.

출생 연도가 수인지 검사할 때는 {anchorTerm CheckedInputEx}`String.Slice.toNat? : String.Slice → Option Nat`라는 내장 함수가 유용하다. 사용자를 배려하려면 먼저 {anchorName CheckedInputEx}`String.trimAscii`로 앞뒤 공백을 제거하는 편이 좋다.

```anchor checkYearIsNat
def checkYearIsNat (year : String) : Validate (Field × String) Nat :=
  match year.trimAscii.toNat? with
  | none => reportError "birth year" "Must be digits"
  | some n => pure n
```

:::paragraph
입력한 연도가 기대한 범위에 속하는지 확인하려면 증거를 제공하는 {kw}`if` 구문을 중첩해서 쓴다.

```anchor checkBirthYear
def checkBirthYear (thisYear year : Nat) :
    Validate (Field × String) {y : Nat // y > 1900 ∧ y ≤ thisYear} :=
  if h : year > 1900 then
    if h' : year ≤ thisYear then
      pure ⟨year, by simp [*]⟩
    else reportError "birth year" s!"Must be no later than {thisYear}"
  else reportError "birth year" "Must be after 1900"
```
:::

:::paragraph
마지막으로 {anchorTerm checkInput}`<*>`를 이용해 세 구성 요소를 조합한다.

```anchor checkInput
def checkInput (year : Nat) (input : RawInput) :
    Validate (Field × String) (CheckedInput year) :=
  pure CheckedInput.mk <*>
    checkName input.name <*>
    (checkYearIsNat input.birthYear).andThen fun birthYearAsNat =>
      checkBirthYear year birthYearAsNat
```
:::

:::paragraph
{anchorName checkDavid1984}`checkInput`을 시험해 보면 실제로 여러 문제를 한꺼번에 알려 줄 수 있다.
```anchor checkDavid1984
#eval checkInput 2023 {name := "David", birthYear := "1984"}
```
```anchorInfo checkDavid1984
Validate.ok { name := "David", birthYear := 1984 }
```
```anchor checkBlank2045
#eval checkInput 2023 {name := "", birthYear := "2045"}
```
```anchorInfo checkBlank2045
Validate.errors { head := ("name", "Required"), tail := [("birth year", "Must be no later than 2023")] }
```
```anchor checkDavidSyzygy
#eval checkInput 2023 {name := "David", birthYear := "syzygy"}
```
```anchorInfo checkDavidSyzygy
Validate.errors { head := ("birth year", "Must be digits"), tail := [] }
```
:::

{anchorName checkInput}`checkInput`으로 양식을 검증하는 예에서 {anchorName ApplicativeNames}`Applicative`가 {anchorName MonadExtends}`Monad`보다 유리한 이유 하나를 알 수 있다. {lit}`>>=`는 첫 단계의 값에 따라 나머지 프로그램의 실행을 바꿀 수 있다. 따라서 다음 단계에 전달하려면 첫 단계에서 값을 _반드시_ 받아야 한다. 오류가 발생하는 등 값을 받지 못하면 {lit}`>>=`는 나머지 프로그램을 실행할 수 없다. {anchorName Validate}`Validate`는 그래도 나머지 프로그램을 실행하는 일이 왜 유용한지 보여 준다. 앞에서 얻은 데이터가 필요하지 않은 경우에는 뒤의 코드를 실행해 유용한 정보, 여기서는 추가 검증 오류를 얻을 수 있다. {anchorName ApplicativeNames}`Applicative`의 {lit}`<*>`는 두 인수를 모두 실행한 뒤 결과를 조합할 수 있다. 마찬가지로 {lit}`>>=`는 순차 실행을 강제한다. 다음 단계는 앞 단계가 끝나야 실행할 수 있다. 대체로 유용한 성질이지만, 프로그램에서 실제로 어떤 데이터가 어떤 데이터에 의존하는지만 보고 서로 다른 스레드에서 병렬로 실행할 기회는 사라진다. {anchorName MonadExtends}`Monad`처럼 더 강력한 추상화는 API 사용자에게 더 많은 자유를 주는 대신 API를 구현하는 사람의 선택은 제한한다.
