module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "Examples.Props"

set_option pp.rawOnError true

#doc (Manual) "막간: 명제, 증명, 인덱스로 원소 찾기" =>
%%%
file := "Interlude___-Propositions___-Proofs___-and-Indexing"
tag := "props-proofs-indexing"
number := false
htmlSplit := .never
%%%

여러 언어에서처럼 Lean에서도 대괄호 안에 *인덱스*(index)를 적어 배열이나 리스트의 원소를 찾는다.
예를 들어 {moduleTerm}`woodlandCritters`를 다음처럼 정의하면

```anchor woodlandCritters
def woodlandCritters : List String :=
  ["hedgehog", "deer", "snail"]
```

각 원소를 다음과 같이 꺼낼 수 있다.

```anchor animals
def hedgehog := woodlandCritters[0]
def deer := woodlandCritters[1]
def snail := woodlandCritters[2]
```

그런데 네 번째 원소를 꺼내려 하면 실행하기도 전에 컴파일 오류가 난다.

```anchor outOfBounds
def oops := woodlandCritters[3]
```

```anchorError outOfBounds
failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
⊢ 3 < woodlandCritters.length
```

이 메시지는 Lean이 원소에 안전하게 접근할 수 있는지 확인하려고 {moduleTerm}`3 < woodlandCritters.length`(즉 {moduleTerm}`3 < List.length woodlandCritters`)을 수학적으로 증명하려 했지만 자동으로 증명할 수 없었다는 뜻이다.
범위 밖의 원소에 접근하는 일은 흔한 버그다. Lean은 프로그래밍 언어이자 정리 증명기라는 특성을 활용해 이런 오류를 최대한 막는다.

어떻게 이런 검사가 가능한지 이해하려면 명제, 증명, 택틱이라는 세 개념을 알아야 한다.

# 명제와 증명
%%%
tag := "propositions-and-proofs"
%%%

*명제*(proposition)는 참이나 거짓을 따질 수 있는 진술이다.
다음은 모두 명제다.

 * $`1 + 1 = 2`
 * 덧셈은 교환법칙을 만족한다.
 * 소수는 무한히 많다.
 * $`1 + 1 = 15`
 * 파리는 프랑스의 수도다.
 * 부에노스아이레스는 대한민국의 수도다.
 * 모든 새는 날 수 있다.

반면 뜻이 통하지 않는 진술은 명제가 아니다.
다음 문장들은 문법에 맞더라도 어느 것도 명제가 아니다.

 * 1 + 초록색 = 아이스크림
 * 모든 수도는 소수다.
 * 적어도 하나의 고르그는 플리프다.

명제에는 두 종류가 있다. 개념을 어떻게 정의했는지에만 의존하는 순수 수학 명제가 있고, 현실 세계의 사실에 관한 명제가 있다.
Lean 같은 정리 증명기가 다루는 것은 전자다. 펭귄이 날 수 있는지, 어떤 도시의 법적 지위가 무엇인지는 정리 증명기가 답할 문제가 아니다.

*증명*(proof)은 명제가 참임을 납득시키는 논증이다.
수학 명제를 증명할 때는 관련 개념의 정의와 논리적 추론 규칙을 이용한다.
대부분의 증명은 사람이 읽고 이해하도록 쓰기 때문에 번거로운 세부 단계는 많이 생략한다.
Lean 같은 컴퓨터 지원 정리 증명기는 수학자가 세부 단계를 상당 부분 생략하고도 증명을 작성할 수 있도록 설계했다. 빠진 단계를 명시적으로 채워 넣는 일은 소프트웨어의 몫이다.
이렇게 채워 넣은 단계는 기계적으로 검사할 수 있으므로 미처 보지 못한 빈틈이나 실수가 남을 가능성이 줄어든다.

Lean에서 프로그램의 타입은 그 프로그램을 어떻게 사용할 수 있는지 알려 준다.
예를 들어 {moduleTerm}`Nat → List String` 타입의 프로그램은 {moduleTerm}`Nat`을 인수로 받아 문자열 리스트를 만드는 함수다.
달리 말해 각 타입은 무엇이 그 타입에 속하는 프로그램인지 정한다.

Lean에서는 명제도 타입이다.
명제는 그 진술이 참이라는 *증거*(evidence)로 무엇을 인정할지 정한다.
이런 증거를 제시하고 Lean이 검사하면 명제가 증명된다.
반대로 명제가 거짓이면 그런 증거를 구성할 수 없다.

예를 들어 명제 $`1 + 1 = 2`는 Lean에 그대로 적을 수 있다.
그 증거는 *반사성*(reflexivity)의 이름을 줄여 쓴 생성자 {moduleTerm}`rfl`이다.
수학에서 모든 원소가 자기 자신과 관계를 맺으면 그 관계가 _반사적_이라고 한다. 두 대상이 같다는 관계라면 당연히 갖추어야 할 기본 성질이다.
{moduleTerm}`1 + 1`을 계산하면 {moduleTerm}`2`가 되므로 두 식은 실은 같다.

```anchor onePlusOneIsTwo
def onePlusOneIsTwo : 1 + 1 = 2 := rfl
```

반면 {moduleTerm}`rfl`로 거짓 명제 $`1 + 1 = 15`를 증명할 수는 없다.

```anchor onePlusOneIsFifteen
def onePlusOneIsFifteen : 1 + 1 = 15 := rfl
```

```anchorError onePlusOneIsFifteen
Type mismatch
  rfl
has type
  ?m.16 = ?m.16
but is expected to have type
  1 + 1 = 15
```

이 오류 메시지는 등식 양변이 이미 같은 수일 때 {moduleTerm}`rfl`로 두 식이 같음을 증명할 수 있다는 뜻이다.
{moduleTerm}`1 + 1`은 평가하면 곧바로 {moduleTerm}`2`가 되므로 두 식을 같은 것으로 취급한다. 그래서 Lean이 {moduleTerm}`onePlusOneIsTwo`를 받아들인다.
{moduleTerm}`Type`가 {moduleTerm}`Nat`, {moduleTerm}`String`, {moduleTerm}`List (Nat × String × (Int → Float))`처럼 자료구조나 함수를 나타내는 타입들의 타입이듯이, {moduleTerm}`Prop`은 명제들의 타입이다.

증명한 명제를 *정리*(theorem)라고 한다.
Lean에서는 관례적으로 정리를 선언할 때 {kw}`def` 대신 {kw}`theorem` 키워드를 쓴다.
이렇게 하면 독자는 어느 선언을 수학적 증명으로 읽어야 하고 어느 선언이 정의인지 알아보기 쉽다.
증명에서는 대체로 명제가 참이라는 증거가 있다는 사실이 중요하며, _어떤_ 증거를 주었는지는 그다지 중요하지 않다.
반면 정의에서는 어떤 값을 택했는지가 중요하다. 언제나 {anchorTerm SomeNats}`0`을 반환하도록 덧셈을 정의한다면 분명 잘못된 정의다.
뒤에 나오는 증명에서는 앞선 증명의 세부 내용이 중요하지 않으므로 {kw}`theorem` 키워드를 쓰면 Lean 컴파일러가 더 많은 작업을 병렬로 처리할 수 있다.

앞의 예를 다음처럼 다시 쓸 수 있다.

```anchor onePlusOneIsTwoProp
def OnePlusOneIsTwo : Prop := 1 + 1 = 2

theorem onePlusOneIsTwo : OnePlusOneIsTwo := rfl
```


# 택틱
%%%
tag := "tactics"
%%%

증명을 작성할 때는 보통 증거를 직접 적는 대신 *택틱*(tactic)을 쓴다.
택틱은 명제의 증거를 구성하는 작은 프로그램이다.
이 프로그램은 *증명 상태*(proof state)에서 실행된다. 증명 상태에는 현재 증명해야 할 진술인 *목표*(goal)와 증명에 쓸 수 있는 가정이 담겨 있다.
목표에 택틱을 실행하면 새 목표들이 담긴 증명 상태를 얻는다. 모든 목표를 증명하면 증명이 끝난다.

택틱으로 증명을 쓰려면 정의의 본문을 {kw}`by`로 시작한다.
{kw}`by`를 쓰면 그다음에 들여쓴 블록이 끝날 때까지 Lean이 택틱 모드로 들어간다.
이 모드에서는 현재 증명 상태가 어떻게 바뀌는지 계속 확인할 수 있다.
{anchorTerm onePlusOneIsTwoTactics}`onePlusOneIsTwo`의 증명은 택틱으로 작성해도 짧다.

```anchor onePlusOneIsTwoTactics
theorem onePlusOneIsTwo : 1 + 1 = 2 := by
  decide
```

{tactic}`decide` 택틱은 *결정 절차*(decision procedure)를 호출한다. 이는 진술의 참·거짓을 판정하고 어느 쪽이든 그 판정을 뒷받침하는 증명을 반환하는 프로그램이다.
주로 {anchorTerm SomeNats}`1`이나 {anchorTerm SomeNats}`2`처럼 구체적인 값을 다룰 때 쓴다.
이 책에서 중요하게 쓰는 다른 택틱으로는 ‘단순화하다’(simplify)를 줄인 {tactic}`simp`와 여러 정리를 자동으로 증명할 수 있는 {tactic}`grind`가 있다.

택틱이 유용한 이유는 여러 가지다.
 1. 많은 증명은 세세한 단계까지 모두 적으면 복잡하고 지루하다. 택틱으로 이런 부분을 자동화할 수 있다.
 2. 택틱을 사용한 증명은 시간이 지나도 유지 보수하기가 쉽다. 자동화에 유연성이 있어서 정의가 조금 바뀌어도 증명이 계속 작동할 수 있다.
 3. 택틱 하나로 여러 정리를 증명할 수 있으므로 Lean이 내부에서 택틱을 실행하면 사용자가 일일이 증명을 쓸 필요가 없다. 예를 들어 배열의 원소를 찾으려면 인덱스가 범위 안에 있다는 증명이 필요하다. 대개는 사용자가 신경 쓰지 않아도 택틱이 증명을 구성해 준다.

Lean은 인덱스 표기를 처리할 때 내부적으로 택틱을 써서 접근의 안전성을 증명한다.
이 택틱은 여러 산술적 사실과 현재 문맥에서 알려진 사실을 조합해 인덱스가 범위 안에 있음을 증명하려고 한다.

{tactic}`simp`는 Lean 증명에서 두루 쓰이는 택틱이다. 목표를 가능한 한 간단한 꼴로 재작성한다.
이렇게 진술을 단순화하다 보면 자동으로 증명할 수 있는 경우가 많다.
내부적으로는 상세한 형식 증명이 만들어지지만 {tactic}`simp`를 쓰는 사람이 그 복잡한 과정을 직접 다룰 필요는 없다.

{tactic}`decide`처럼 {tactic}`grind`도 증명을 마무리할 때 쓴다.
SMT 솔버에서 쓰는 여러 기법을 활용해 다양한 정리를 증명할 수 있다.
{tactic}`simp`와 달리 {tactic}`grind`는 증명을 일부만 진행하고 남겨 두는 법이 없다. 끝까지 증명하거나 실패한다.
{tactic}`grind`는 강력할 뿐 아니라 동작을 조정하고 확장할 수도 있다. 정리를 증명하지 못했을 때는 숙련된 사용자가 실패 원인을 진단할 수 있도록 많은 정보를 출력한다.
처음 배우는 독자에게는 정보가 너무 많을 수 있으므로 이 장에서는 {tactic}`decide`와 {tactic}`simp`만 사용한다.

# 논리 연산자
%%%
tag := "connectives"
%%%

‘그리고’, ‘또는’, ‘참’, ‘거짓’, ‘아니다’처럼 논리를 구성하는 기본 요소를 {termAnchor "--tech-term-logical-connectives"}[]{deftech (key := "logical connective")}[*논리 연산자*](logical connective)라고 한다.
각 연산자는 그 결과가 참이라는 증거로 무엇이 필요한지 정한다.
예를 들어 “_A_ 그리고 _B_”를 증명하려면 _A_와 _B_를 모두 증명해야 한다.
따라서 “_A_ 그리고 _B_”의 증거는 _A_의 증거와 _B_의 증거를 담은 쌍이다.
마찬가지로 “_A_ 또는 _B_”의 증거는 _A_의 증거나 _B_의 증거 중 하나다.

실제로 이런 연산자는 대부분 데이터 타입처럼 정의하며 생성자도 있다.
{anchorTerm AndProp}`A`와 {anchorTerm AndProp}`B`가 명제라면 “{anchorTerm AndProp}`A` 그리고 {anchorTerm AndProp}`B`”도 명제이고 {anchorTerm AndProp}`A ∧ B`라고 쓴다.
{anchorTerm AndProp}`A ∧ B`의 증거는 타입이 {anchorTerm AndIntro}`A → B → A ∧ B`인 생성자 {anchorTerm AndIntro}`And.intro`으로 만든다.
{anchorTerm AndIntro}`A`와 {anchorTerm AndIntro}`B`에 구체적인 명제를 넣으면 {anchorTerm AndIntroEx}`1 + 1 = 2 ∧ "Str".append "ing" = "String"`을 {anchorTerm AndIntroEx}`And.intro rfl rfl`로 증명할 수 있다.
물론 {tactic}`decide`로도 이 증명을 찾을 수 있다.

```anchor AndIntroExTac
theorem addAndAppend : 1 + 1 = 2 ∧ "Str".append "ing" = "String" := by
  decide
```


마찬가지로 “{anchorTerm OrProp}`A` 또는 {anchorTerm OrProp}`B`”({anchorTerm OrProp}`A ∨ B`)에는 생성자가 두 개 있다. “{anchorTerm OrProp}`A` 또는 {anchorTerm OrProp}`B`”의 증명에는 두 명제 중 하나만 참이어도 충분하기 때문이다.
첫 번째 생성자는 타입이 {anchorTerm OrIntro1}`A → A ∨ B`인 {anchorTerm OrIntro1}`Or.inl`이고, 두 번째는 타입이 {anchorTerm OrIntro2}`B → A ∨ B`인 {anchorTerm OrIntro2}`Or.inr`이다.

*함의*(implication), 곧 “{anchorTerm impliesDef}`A`이면 {anchorTerm impliesDef}`B`이다”는 함수로 표현한다.
구체적으로 {anchorTerm impliesDef}`A`의 증거를 {anchorTerm impliesDef}`B`의 증거로 바꾸는 함수 자체가 바로 {anchorTerm impliesDef}`A`가 {anchorTerm impliesDef}`B`를 함의한다는 증거다.
이는 {anchorTerm impliesDef}`A → B`를 {anchorTerm impliesDef}`¬A ∨ B`의 약기로 보는 익숙한 설명과는 다르지만 두 표현은 동등하다.

‘그리고’의 증거는 생성자로 만들기 때문에 패턴 매칭으로 분해할 수 있다.
예를 들어 ‘{anchorTerm andImpliesOr}`A` 그리고 {anchorTerm andImpliesOr}`B`’이 ‘{anchorTerm andImpliesOr}`A` 또는 {anchorTerm andImpliesOr}`B`’를 함의한다는 증명은 ‘{anchorTerm andImpliesOr}`A` 그리고 {anchorTerm andImpliesOr}`B`’의 증거에서 {anchorTerm andImpliesOr}`A`의 증거(또는 {anchorTerm andImpliesOr}`B`의 증거)를 꺼내 ‘{anchorTerm andImpliesOr}`A` 또는 {anchorTerm andImpliesOr}`B`’의 증거를 만드는 함수다.

```anchor andImpliesOr
theorem andImpliesOr : A ∧ B → A ∨ B :=
  fun andEvidence =>
    match andEvidence with
    | And.intro a b => Or.inl a
```


:::table +header
*
  - 논리 연산자
  - Lean 구문
  - 증거
*
 -  참
 -  {anchorName connectiveTable}`True`
 -  {anchorTerm connectiveTable}`True.intro : True`

*
 -  거짓
 -  {anchorName connectiveTable}`False`
 -  증거 없음

*
 -  {anchorName connectiveTable}`A` 그리고 {anchorName connectiveTable}`B`
 -  {anchorTerm connectiveTable}`A ∧ B`
 -  {anchorTerm connectiveTable}`And.intro : A → B → A ∧ B`

*
 -  {anchorName connectiveTable}`A` 또는 {anchorName connectiveTable}`B`
 -  {anchorTerm connectiveTable}`A ∨ B`
 -  {anchorTerm connectiveTable}`Or.inl : A → A ∨ B` 또는 {anchorTerm connectiveTable}`Or.inr : B → A ∨ B`

*
 -  {anchorName connectiveTable}`A`이면 {anchorName connectiveTable}`B`
 -  {anchorTerm connectiveTable}`A → B`
 -  {anchorName connectiveTable}`A`의 증거를 {anchorName connectiveTable}`B`의 증거로 바꾸는 함수

*
 -  {anchorName connectiveTable}`A`가 아님
 -  {anchorTerm connectiveTable}`¬A`
 -  {anchorName connectiveTable}`A`의 증거가 주어지면 {anchorName connectiveTable}`False`의 증거로 바꿀 함수


:::

{tactic}`decide` 택틱은 이런 논리 연산자를 포함하는 정리도 증명할 수 있다. 다음 예를 보자.

```anchor connectivesD
theorem onePlusOneOrLessThan : 1 + 1 = 2 ∨ 3 < 5 := by decide
theorem notTwoEqualFive : ¬(1 + 1 = 5) := by decide
theorem trueIsTrue : True := by decide
theorem trueOrFalse : True ∨ False := by decide
theorem falseImpliesTrue : False → True := by decide
```


# 증거를 인수로 전달하기
%%%
tag := "evidence-passing"
%%%

리스트에서 안전하게 원소를 찾으려면 리스트의 길이가 일정한 값 이상이어야 할 때가 있다. 그런데 리스트가 구체적인 값이 아니라 변수일 수도 있다.
이때 안전하게 접근하려면 리스트가 충분히 길다는 증거가 필요하다.
간단한 방법은 자료구조의 원소를 찾는 함수에 안전성을 보이는 증거를 인수로 전달하는 것이다.
예를 들어 리스트에서 세 번째 원소를 반환하는 함수는 일반적으로 안전하지 않다. 리스트의 원소가 0개, 1개 또는 2개일 수 있기 때문이다.

```anchor thirdErr
def third (xs : List α) : α := xs[2]
```

```anchorError thirdErr
failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
α : Type ?u.5379
xs : List α
⊢ 2 < xs.length
```

하지만 인덱스로 안전하게 접근할 수 있다는 증거를 함수의 인수로 추가하면, 리스트에 원소가 적어도 세 개 있음을 보이는 일을 호출하는 쪽에 맡길 수 있다.

```anchor third
def third (xs : List α) (ok : xs.length > 2) : α := xs[2]
```

여기서 {anchorTerm third}`xs.length > 2`는 {anchorTerm third}`xs`의 원소가 두 개보다 많은지 _검사하는_ 프로그램이 아니다.
참일 수도 거짓일 수도 있는 명제이며, 인수 {anchorTerm third}`ok`에는 이 명제가 참이라는 증거를 주어야 한다.

구체적인 리스트를 전달할 때는 길이를 알고 있다.
이런 경우에는 {anchorTerm thirdCritters}`by decide`가 증거를 자동으로 구성할 수 있다.

```anchor thirdCritters
#eval third woodlandCritters (by decide)
```

```anchorInfo thirdCritters
"snail"
```


# 증거 없이 인덱스로 접근하기
%%%
tag := "indexing-without-evidence"
%%%

인덱스가 범위 안에 있음을 증명하기 어려울 때 쓸 수 있는 다른 방법도 있다.
물음표를 붙이면 {anchorName thirdOption}`Option` 값을 얻는다. 범위 안이면 {anchorName OptionNames}`some`에 원소가 담겨 나오고, 범위 밖이면 {anchorName OptionNames}`none`이 나온다.
예를 들어 다음과 같다.


```anchor thirdOption
def thirdOption (xs : List α) : Option α := xs[2]?
```

```anchor thirdOptionCritters
#eval thirdOption woodlandCritters
```

```anchorInfo thirdOptionCritters
some "snail"
```

```anchor thirdOptionTwo
#eval thirdOption ["only", "two"]
```

```anchorInfo thirdOptionTwo
none
```

:::paragraph
인덱스가 범위 밖이면 {moduleTerm}`Option` 값을 반환하는 대신 프로그램을 중단시키는 표기도 있다.

```anchor crittersBang
#eval woodlandCritters[1]!
```

```anchorInfo crittersBang
"deer"
```
:::


# 마주칠 수 있는 메시지
%%%
tag := "props-proofs-indexing-messages"
%%%
{anchorTerm thirdRabbitErr}`decide` 택틱은 진술이 참임을 증명할 수도 있고 거짓임을 증명할 수도 있다.
원소가 하나인 리스트에 원소가 두 개보다 많다고 증명해 달라고 하면, 그 진술이 실제로 거짓임을 알려 주는 오류가 나온다.

```anchor thirdRabbitErr
#eval third ["rabbit"] (by decide)
```


```anchorError thirdRabbitErr
Tactic `decide` proved that the proposition
  ["rabbit"].length > 2
is false
```


{tactic}`simp`와 {tactic}`decide` 택틱은 {kw}`def`로 작성한 정의를 자동으로 펼치지 않는다.
{anchorTerm onePlusOneIsStillTwo}`simp`로 {anchorTerm onePlusOneIsStillTwo}`OnePlusOneIsTwo`를 증명하려고 하면 실패한다.

```anchor onePlusOneIsStillTwo
theorem onePlusOneIsStillTwo : OnePlusOneIsTwo := by simp
```

오류 메시지는 아무 진전도 없었다고만 알려 준다. {anchorTerm onePlusOneIsStillTwo}`OnePlusOneIsTwo`의 정의를 펼치지 않고는 증명을 진행할 수 없기 때문이다.

```anchorError onePlusOneIsStillTwo
`simp` made no progress
```

{anchorTerm onePlusOneIsStillTwo2}`decide`를 사용해도 실패한다.

```anchor onePlusOneIsStillTwo2
theorem onePlusOneIsStillTwo : OnePlusOneIsTwo := by decide
```

이 역시 {anchorName onePlusOneIsStillTwo2}`OnePlusOneIsTwo`의 정의를 펼치지 않기 때문이다.

```anchorError onePlusOneIsStillTwo2
failed to synthesize
  Decidable OnePlusOneIsTwo

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
```

{anchorName onePlusOneIsStillTwo}`OnePlusOneIsTwo`의 정의에 {ref "abbrev-vs-def"}[{kw}`abbrev`를 쓰면 문제가 해결된다]. 정의를 펼칠 수 있다고 표시하기 때문이다.

인덱스로 접근해도 안전하다는 증거를 컴파일 시점에 찾지 못했을 때의 오류 외에, 비안전 접근을 쓰는 다형적 함수에서 다음 메시지가 나올 수도 있다.

```anchor unsafeThird
def unsafeThird (xs : List α) : α := xs[2]!
```


```anchorError unsafeThird
failed to synthesize instance of type class
  Inhabited α

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

이 제약은 Lean을 정리를 증명하는 논리 체계이자 프로그래밍 언어로 쓸 수 있게 하는 데 필요하다.
구체적으로 프로그램이 실행 중에 중단될 수 있으려면 그 결과 타입에 값이 적어도 하나 있어야 한다.
Lean에서 명제는 그것이 참이라는 증거를 분류하는 타입이기 때문이다. 거짓 명제에는 그런 증거가 없다.
빈 타입의 프로그램도 중단될 수 있다면 그 프로그램을 거짓 명제의 가짜 증거로 쓸 수 있을 것이다.

Lean은 내부적으로 값이 적어도 하나 있다고 알려진 타입들을 표에 기록한다.
오류 메시지는 임의의 타입 {anchorTerm unsafeThird}`α`가 반드시 이 표에 들어 있지는 않다는 뜻이다.
다음 장에서는 표에 항목을 추가하는 방법과 {anchorTerm unsafeThird}`unsafeThird` 같은 함수를 올바르게 작성하는 방법을 다룬다.

리스트와 인덱스 접근용 대괄호 사이에 공백을 넣어도 오류가 난다.

```anchor extraSpace
#eval woodlandCritters [1]
```


```anchorError extraSpace
Function expected at
  woodlandCritters
but this term has type
  List String

Note: Expected a function because this term is being applied to the argument
  [1]
```

공백을 넣으면 Lean은 이 식을 함수 적용으로 해석하고 인덱스 부분은 수 하나를 담은 리스트로 해석한다.
{anchorTerm woodlandCritters}`woodlandCritters`를 함수처럼 사용하려 했기 때문에 이 메시지가 나온다.

## 연습문제
%%%
tag := "props-proofs-indexing-exercises"
%%%

* {anchorTerm exercises}`rfl`로 다음 정리를 증명하라. {anchorTerm exercises}`2 + 3 = 5`, {anchorTerm exercises}`15 - 8 = 7`, {anchorTerm exercises}`"Hello, ".append "world" = "Hello, world"`. {anchorTerm exercises}`rfl`로 {anchorTerm exercises}`5 < 18`를 증명하려 하면 어떻게 되는가? 그 이유는 무엇인가?
* {anchorTerm exercises}`by decide`로 다음 정리를 증명하라. {anchorTerm exercises}`2 + 3 = 5`, {anchorTerm exercises}`15 - 8 = 7`, {anchorTerm exercises}`"Hello, ".append "world" = "Hello, world"`, {anchorTerm exercises}`5 < 18`.
* 리스트에서 다섯 번째 원소를 찾는 함수를 작성하라. 안전하게 접근할 수 있다는 증거를 함수의 인수로 전달하라.
