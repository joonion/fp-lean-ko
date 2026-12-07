module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad"

#doc (Manual) "대안 선택" =>
%%%
file := "Alternatives"
tag := "alternative"
%%%


# 실패에서 복구하기
%%%
tag := "alternative-recovery"
%%%

입력이 여러 조건 중 하나만 충족해도 되는 상황에서도 {anchorName Validate}`Validate`를 쓸 수 있다. 입력 양식 {anchorName RawInput}`RawInput`에 기존 시스템의 관례를 반영한다면 앞서 본 업무 규칙 대신 다음 규칙을 적용할 수 있다.

 1. 개인 사용자는 모두 출생 연도를 네 자리 수로 입력해야 한다.
 2. 오래된 기록은 불완전하므로 1970년 이전에 태어난 사용자는 이름을 입력하지 않아도 된다.
 3. 1970년 이후에 태어난 사용자는 이름을 입력해야 한다.
 4. 회사는 출생 연도에 {anchorTerm checkCompany}`"FIRM"`을 입력하고 회사 이름을 적어야 한다.

정작 1970년에 태어난 사용자를 위한 규정은 따로 없다. 이들은 입력을 포기하거나, 출생 연도를 속이거나, 전화를 걸 것으로 예상한다. 회사는 이 정도는 사업을 하면서 감수할 만한 비용이라고 여긴다.

이 규칙에 따라 얻을 수 있는 값은 다음 귀납적 타입으로 나타낼 수 있다.

```anchor LegacyCheckedInput
abbrev NonEmptyString := {s : String // s ≠ ""}

inductive LegacyCheckedInput where
  | humanBefore1970 :
    (birthYear : {y : Nat // y > 999 ∧ y < 1970}) →
    String →
    LegacyCheckedInput
  | humanAfter1970 :
    (birthYear : {y : Nat // y > 1970}) →
    NonEmptyString →
    LegacyCheckedInput
  | company :
    NonEmptyString →
    LegacyCheckedInput
deriving Repr
```

검증기는 세 경우를 모두 처리해야 하므로 조금 더 복잡하다. {kw}`if` 식을 여러 겹 중첩할 수도 있지만, 세 경우를 따로 설계한 다음 조합하는 편이 쉽다. 그러려면 오류 메시지를 보존하면서 실패에서 복구할 방법이 필요하다.

```anchor ValidateorElse
def Validate.orElse
    (a : Validate ε α)
    (b : Unit → Validate ε α) :
    Validate ε α :=
  match a with
  | .ok x => .ok x
  | .errors errs1 =>
    match b () with
    | .ok x => .ok x
    | .errors errs2 => .errors (errs1 ++ errs2)
```

이런 실패 복구 패턴은 자주 쓰이므로 Lean에는 {anchorName OrElse}`OrElse`라는 타입 클래스에 연결된 전용 구문이 있다.

```anchor OrElse
class OrElse (α : Type) where
  orElse : α → (Unit → α) → α
```
식 {anchorTerm OrElseSugar}`E1 <|> E2`는 {anchorTerm OrElseSugar}`OrElse.orElse E1 (fun () => E2)`을 줄여 쓴 것이다. {anchorName Validate}`Validate`에 {anchorName OrElse}`OrElse` 인스턴스를 정의하면 이 구문을 오류 복구에 쓸 수 있다.

```anchor OrElseValidate
instance : OrElse (Validate ε α) where
  orElse := Validate.orElse
```

{anchorName LegacyCheckedInput}`LegacyCheckedInput`의 각 생성자에 맞는 검증기를 조합해 전체 검증기를 만들 수 있다. 회사라면 출생 연도가 문자열 {anchorTerm checkCompany}`"FIRM"`이어야 하고 이름은 비어 있으면 안 된다. 그런데 {anchorName names1}`LegacyCheckedInput.company` 생성자에는 출생 연도를 담는 자리 자체가 없어 {anchorTerm checkCompanyProv}`<*>`만으로는 이 규칙을 구현하기가 까다롭다. 방법은 인수를 무시하는 함수를 {anchorTerm checkCompanyProv}`<*>`와 함께 쓰는 것이다.

불리언 조건이 성립하는지만 검사하고 타입에 그 증거를 기록할 필요가 없다면 {anchorName checkThat}`checkThat`을 쓸 수 있다.

```anchor checkThat
def checkThat (condition : Bool)
    (field : Field) (msg : String) :
    Validate (Field × String) Unit :=
  if condition then pure () else reportError field msg
```
다음 {anchorName checkCompanyProv}`checkCompany` 정의에서는 {anchorName checkCompanyProv}`checkThat`으로 검사한 뒤 결과로 나온 {anchorName checkThat}`Unit` 값을 버린다.

```anchor checkCompanyProv
def checkCompany (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  pure (fun () name => .company name) <*>
    checkThat (input.birthYear == "FIRM")
      "birth year" "FIRM if a company" <*>
    checkName input.name
```

이 정의는 조금 번잡하다. 두 가지 방법으로 간단히 해 보자. 먼저 첫 번째 {anchorTerm checkCompanyProv}`<*>`를 첫 인수의 결과값을 알아서 버리는 전용 연산자 {anchorTerm checkCompany}`*>`로 바꾼다. 이 연산자도 {anchorName ClassSeqRight}`SeqRight`라는 타입 클래스에서 동작을 정하며, {anchorTerm seqRightSugar}`E1 *> E2`는 {anchorTerm seqRightSugar}`SeqRight.seqRight E1 (fun () => E2)`를 짧게 쓴 구문이다.

```anchor ClassSeqRight
class SeqRight (f : Type → Type) where
  seqRight : f α → (Unit → f β) → f β
```
{anchorName ClassSeqRight}`seqRight`의 기본 구현은 {anchorName fakeSeq}`seq`를 이용한다. 정의는 {lit}`seqRight (a : f α) (b : Unit → f β) : f β := pure (fun _ x => x) <*> a <*> b ()`이다.

{anchorName ClassSeqRight}`seqRight`를 쓰면 {anchorName checkCompanyProv2}`checkCompany`가 더 간단해진다.

```anchor checkCompanyProv2
def checkCompany (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  checkThat (input.birthYear == "FIRM")
    "birth year" "FIRM if a company" *>
  pure .company <*> checkName input.name
```
한 번 더 줄일 수 있다. 모든 {anchorName ApplicativeExcept}`Applicative`에서 {anchorTerm ApplicativeLaws}`pure f <*> E`는 {anchorTerm ApplicativeLaws}`f <$> E`와 동등하다. 즉 {anchorName ApplicativeExtendsFunctorOne}`pure`로 {anchorName ApplicativeExtendsFunctorOne}`Applicative` 타입 안에 넣은 함수를 적용할 때 굳이 {anchorName fakeSeq}`seq`를 쓸 필요가 없다. {anchorName ApplicativeLaws}`Functor.map`으로 바로 적용해도 된다. 이렇게 고친 결과는 다음과 같다.

```anchor checkCompany
def checkCompany (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  checkThat (input.birthYear == "FIRM")
    "birth year" "FIRM if a company" *>
  .company <$> checkName input.name
```

{anchorName LegacyCheckedInput}`LegacyCheckedInput`의 나머지 두 생성자는 필드에 서브타입을 쓴다. 서브타입을 검사하는 범용 도구가 있으면 이 두 경우의 검증기도 읽기 쉬워진다.

```anchor checkSubtype
def checkSubtype {α : Type} (v : α) (p : α → Prop) [Decidable (p v)]
    (err : ε) : Validate ε {x : α // p x} :=
  if h : p v then
    pure ⟨v, h⟩
  else
    .errors { head := err, tail := [] }
```
함수의 인수 목록에서 타입 클래스 {anchorTerm checkSubtype}`[Decidable (p v)]`는 반드시 인수 {anchorName checkSubtype}`v`와 {anchorName checkSubtype}`p`를 명시한 다음에 와야 한다. 그렇지 않으면 직접 지정한 값 대신 자동으로 생긴 별도의 암시적 인수를 가리키게 된다. {anchorName checkSubtype}`Decidable` 인스턴스가 있어야 {kw}`if`로 명제 {anchorTerm checkSubtype}`p v`를 검사할 수 있다.

개인 사용자에 해당하는 두 경우에는 도구를 더 준비할 필요가 없다.

```anchor checkHumanBefore1970
def checkHumanBefore1970 (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  (checkYearIsNat input.birthYear).andThen fun y =>
    .humanBefore1970 <$>
      checkSubtype y (fun x => x > 999 ∧ x < 1970)
        ("birth year", "less than 1970") <*>
      pure input.name
```

```anchor checkHumanAfter1970
def checkHumanAfter1970 (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  (checkYearIsNat input.birthYear).andThen fun y =>
    .humanAfter1970 <$>
      checkSubtype y (· > 1970)
        ("birth year", "greater than 1970") <*>
      checkName input.name
```

{anchorTerm OrElseSugar}`<|>`를 쓰면 세 경우의 검증기를 조합할 수 있다.

```anchor checkLegacyInput
def checkLegacyInput (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  checkCompany input <|>
  checkHumanBefore1970 input <|>
  checkHumanAfter1970 input
```

검증에 성공하면 예상대로 {anchorName LegacyCheckedInput}`LegacyCheckedInput`의 생성자로 만든 값을 반환한다.
```anchor trollGroomers
#eval checkLegacyInput ⟨"Johnny's Troll Groomers", "FIRM"⟩
```
```anchorInfo trollGroomers
Validate.ok (LegacyCheckedInput.company "Johnny's Troll Groomers")
```
```anchor johnny
#eval checkLegacyInput ⟨"Johnny", "1963"⟩
```
```anchorInfo johnny
Validate.ok (LegacyCheckedInput.humanBefore1970 1963 "Johnny")
```
```anchor johnnyAnon
#eval checkLegacyInput ⟨"", "1963"⟩
```
```anchorInfo johnnyAnon
Validate.ok (LegacyCheckedInput.humanBefore1970 1963 "")
```

최악의 입력을 넣으면 발생할 수 있는 오류가 모두 나온다.
```anchor allFailures
#eval checkLegacyInput ⟨"", "1970"⟩
```
```anchorInfo allFailures
Validate.errors
  { head := ("birth year", "FIRM if a company"),
    tail := [("name", "Required"),
             ("birth year", "less than 1970"),
             ("birth year", "greater than 1970"),
             ("name", "Required")] }
```


# {lit}`Alternative` 클래스
%%%
tag := "Alternative"
%%%

실패와 복구를 표현할 수 있는 타입은 많다. {ref "nondeterministic-search"}[여러 모나드에서 산술식을 평가하는 예제]에서 살펴본 {anchorName AlternativeMany}`Many` 모나드가 한 예이고 {anchorName AlternativeOption}`Option`도 그렇다. 둘 다 이유를 밝히지 않고 실패할 수 있다. 무엇이 잘못되었는지 표시해야 하는 {anchorName ApplicativeExcept}`Except`이나 {anchorName Validate}`Validate`와는 이 점이 다르다.

{anchorName FakeAlternative}`Alternative` 클래스는 실패와 복구를 위한 연산을 추가로 갖춘 애플리커티브 펑터를 나타낸다.

```anchor FakeAlternative
class Alternative (f : Type → Type) extends Applicative f where
  failure : f α
  orElse : f α → (Unit → f α) → f α
```
{anchorTerm misc}`Add α`를 구현하면 {anchorTerm misc}`HAdd α α α` 인스턴스가 자동으로 생기듯이 {anchorName FakeAlternative}`Alternative`를 구현하면 {anchorName OrElse}`OrElse` 인스턴스도 얻는다.

```anchor AltOrElse
instance [Alternative f] : OrElse (f α) where
  orElse := Alternative.orElse
```

{anchorName ApplicativeOption}`Option`의 {anchorName FakeAlternative}`Alternative` 구현은 {anchorName ApplicativeOption}`none`가 아닌 첫 번째 인수를 택한다.

```anchor AlternativeOption
instance : Alternative Option where
  failure := none
  orElse
    | some x, _ => some x
    | none, y => y ()
```
마찬가지로 {anchorName AlternativeMany}`Many`의 구현은 대체로 {moduleName (module := Examples.Monads.Many)}`Many.union`과 같은 구조다. 다만 평가를 미루기 위한 {anchorName guard}`Unit` 매개변수의 위치가 달라 세부 구현이 조금 다르다.

```anchor AlternativeMany
def Many.orElse : Many α → (Unit → Many α) → Many α
  | .none, ys => ys ()
  | .more x xs, ys => .more x (fun () => orElse (xs ()) ys)

instance : Alternative Many where
  failure := .none
  orElse := Many.orElse
```

다른 타입 클래스와 마찬가지로 {anchorName FakeAlternative}`Alternative`를 쓰면 {anchorName FakeAlternative}`Alternative`를 구현하는 _어떤_ 애플리커티브 펑터에서나 쓸 수 있는 연산을 여러 가지 정의할 수 있다. 그중 중요한 연산이 {anchorName guard}`guard`다. 결정 가능한 명제가 거짓일 때 {anchorName guard}`failure`를 일으킨다.

```anchor guard
def guard [Alternative f] (p : Prop) [Decidable p] : f Unit :=
  if p then
    pure ()
  else failure
```
모나드 프로그램에서는 실행을 일찍 끝낼 수 있으면 무척 유용하다. {anchorName evenDivisors}`Many`에서는 이런 방식으로 탐색의 한 분기 전체를 걸러 낼 수 있다. 다음 프로그램은 자연수의 약수 중 짝수인 것을 모두 구한다.

```anchor evenDivisors
def Many.countdown : Nat → Many Nat
  | 0 => .none
  | n + 1 => .more n (fun () => countdown n)

def evenDivisors (n : Nat) : Many Nat := do
  let k ← Many.countdown (n + 1)
  guard (k % 2 = 0)
  guard (n % k = 0)
  pure k
```
{anchorTerm evenDivisors20}`20`에 적용하면 예상한 결과가 나온다.
```anchor evenDivisors20
#eval (evenDivisors 20).takeAll
```
```anchorInfo evenDivisors20
[20, 10, 4, 2]
```


# 연습문제
%%%
tag := "Alternative-exercises"
%%%

## 검증 결과를 더 이해하기 쉽게 전달하기
%%%
tag := "Functional-Programming-in-Lean--Functors___-Applicative-Functors___-and-Monads--Alternatives--Exercises--Improve-Validation-Friendliness"
%%%

{anchorTerm OrElseSugar}`<|>`를 쓰는 {anchorName Validate}`Validate` 프로그램이 반환하는 오류는 읽기 어려울 수 있다. 목록에 오류가 들어 있다는 사실만으로는 _어떤_ 실행 경로에서 그 오류에 이를 수 있다는 것밖에 알 수 없다. 오류 보고에 구조를 더해 사용자가 문제를 바로잡을 수 있도록 더 정확하게 안내해 보자.

 * {anchorName misc}`Validate.errors`의 {anchorName Validate}`NonEmptyList`를 타입 변수 하나로 바꾸고, {anchorTerm ApplicativeValidate}`Applicative (Validate ε)`와 {anchorTerm OrElseValidate}`OrElse (Validate ε α)` 인스턴스의 정의를 고쳐 {anchorTerm misc}`Append ε` 인스턴스만 요구하도록 하라.
 * 한 번의 검증에서 얻은 모든 오류를 변환하는 함수 {anchorTerm misc}`Validate.mapErrors : Validate ε α → (ε → ε') → Validate ε' α`를 정의하라.
 * 데이터 타입 {anchorName TreeError}`TreeError`로 오류를 표현하고, 기존 시스템의 검증 절차를 다시 작성해 세 대안 중 어느 경로를 거쳤는지 추적하라.
 * {anchorName TreeError}`TreeError`에 모아 둔 경고와 오류를 사용자가 이해하기 쉽게 출력하는 함수 {anchorTerm misc}`report : TreeError → String`을 작성하라.

```anchor TreeError
inductive TreeError where
  | field : Field → String → TreeError
  | path : String → TreeError → TreeError
  | both : TreeError → TreeError → TreeError

instance : Append TreeError where
  append := .both
```
