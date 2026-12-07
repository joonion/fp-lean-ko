module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"


#doc (Manual) "함수와 정의" =>
%%%
tag := "functions-and-definitions"
file := "Functions-and-Definitions"
%%%

:::paragraph
Lean에서는 {kw}`def` 키워드로 *정의*(definition)를 도입한다.
예를 들어 {anchorTerm helloNameVal}`hello`라는 이름이 문자열 {anchorTerm helloNameVal}`"Hello"`를 가리키도록 정의하려면 다음과 같이 쓴다.

```anchor hello
def hello := "Hello"
```

Lean에서 새 이름을 정의할 때는 {anchorTerm helloNameVal}`=` 대신 콜론과 등호를 붙인 연산자 {anchorTerm hello}`:=`를 쓴다.
{anchorTerm helloNameVal}`=`는 이미 있는 두 식이 같다는 뜻이다. 두 연산자를 구별하면 새 이름을 정의하는 일과 두 식이 같다고 말하는 일을 혼동할 여지가 줄어든다.
:::

:::paragraph
{anchorTerm helloNameVal}`hello`의 정의에서는 식 {anchorTerm helloNameVal}`"Hello"`이 간단해서 Lean이 정의의 타입을 자동으로 알아낸다.
하지만 대다수 정의는 이보다 복잡하므로 보통은 타입을 적어 주어야 한다.
타입은 다음처럼 정의할 이름 뒤에 콜론을 붙이고 그 뒤에 적는다.

```anchor lean
def lean : String := "Lean"
```

:::

:::paragraph
이제 정의한 이름을 쓸 수 있다. 다음 식을 평가해 보자.

```anchor helloLean
#eval String.append hello (String.append " " lean)
```

결과는 다음과 같다.

```anchorInfo helloLean
"Hello Lean"
```

Lean에서는 이름을 정의한 뒤에만 그 이름을 쓸 수 있다.
:::

많은 언어에서 함수를 정의하는 구문은 다른 값을 정의하는 구문과 다르다.
예를 들어 Python에서는 함수 정의를 {kw}`def` 키워드로 시작하고, 다른 값은 등호로 정의한다.
Lean에서는 함수도 다른 값과 똑같이 {kw}`def` 키워드로 정의한다.
그래도 {anchorTerm helloNameVal}`hello`처럼 정의한 이름은 그 값을 _직접_ 가리킨다. 호출할 때마다 같은 결과를 반환하는 인수 없는 함수를 가리키는 것이 아니다.

# 함수 정의하기
%%%
tag := "defining-functions"
%%%

:::paragraph
Lean에서 함수를 정의하는 방법은 여러 가지다. 가장 간단한 방법은 정의의 타입 앞에 함수의 *매개변수*(parameter)를 공백으로 구분해 적는 것이다. 예를 들어 인수에 1을 더하는 함수는 다음과 같이 쓴다.

```anchor add1
def add1 (n : Nat) : Nat := n + 1
```

다음과 같이 {kw}`#eval`로 이 함수를 테스트하면 예상대로 {anchorInfo add1_7}`8`이 나온다.

```anchor add1_7
#eval add1 7
```

:::

:::paragraph
함수를 여러 인수에 적용할 때 인수 사이를 공백으로 구분하듯이, 인수를 여러 개 받는 함수를 정의할 때도 매개변수의 이름과 타입을 한 쌍씩 묶고 각 쌍을 공백으로 구분한다. 두 인수 중 큰 값을 구하는 함수 {anchorName maximum}`maximum`은 {anchorName maximum}`Nat` 타입의 인수 {anchorName Nat}`n`과 {anchorName maximum}`k`를 받아 {anchorName maximum}`Nat`을 반환한다.

```anchor maximum
def maximum (n : Nat) (k : Nat) : Nat :=
  if n < k then
    k
  else n
```

마찬가지로 함수 {anchorName spaceBetween}`spaceBetween`은 두 문자열 사이에 공백을 넣어 하나로 이어 붙인다.

```anchor spaceBetween
def spaceBetween (before : String) (after : String) : String :=
  String.append before (String.append " " after)
```

:::

:::paragraph
{anchorName maximum_eval}`maximum`처럼 정의한 함수에 인수를 전달하면 먼저 본문에서 각 매개변수의 이름을 전달받은 값으로 바꾼다. 그렇게 얻은 본문을 평가하면 결과가 나온다. 다음 예를 보자.

```anchorEvalSteps maximum_eval
maximum (5 + 8) (2 * 7)
===>
maximum 13 14
===>
if 13 < 14 then 14 else 13
===>
14
```

:::

자연수, 정수, 문자열로 평가되는 식은 그 값에 맞는 타입을 갖는다. 각각 {anchorName Nat}`Nat`, {anchorName Positivity}`Int`, {anchorName Book}`String`이다.
함수도 마찬가지다.
{anchorName Nat}`Nat`을 받아 {anchorName Bool}`Bool`을 반환하는 함수의 *함수 타입*(function type)은 {anchorTerm evenFancy}`Nat → Bool`이다. {anchorName Nat}`Nat` 두 개를 받아 {anchorName Nat}`Nat` 하나를 반환하는 함수의 타입은 {anchorTerm currying}`Nat → Nat → Nat`이다.

{kw}`#check` 바로 뒤에 함수 이름을 쓰면 Lean은 특별히 함수의 *타입 시그니처*(type signature)를 보여 준다.
{anchorTerm add1sig}`#check add1`을 입력하면 {anchorInfo add1sig}`add1 (n : Nat) : Nat`이 나온다.
함수 이름을 괄호로 감싸면 Lean이 이름을 일반적인 식으로 처리하므로 함수 타입을 볼 수 있다. {anchorTerm add1type}`#check (add1)`을 입력하면 {anchorInfo add1type}`add1 : Nat → Nat`이 나오고, {anchorTerm maximumType}`#check (maximum)`을 입력하면 {anchorInfo maximumType}`maximum : Nat → Nat → Nat`이 나온다.
이 화살표는 ASCII 문자로 {anchorTerm add1typeASCII}`->`라고 써도 된다. 따라서 앞의 두 함수 타입을 각각 {anchorTerm add1typeASCII}`example : Nat -> Nat := add1`과 {anchorTerm maximumTypeASCII}`example : Nat -> Nat -> Nat := maximum`처럼 쓸 수도 있다.

실제로 모든 함수는 인수를 정확히 하나씩 받는다.
{anchorName maximum3Type}`maximum`처럼 인수를 둘 이상 받는 듯한 함수도 실제로는 인수를 하나 받아 새 함수를 반환한다.
이 새 함수가 다음 인수를 받고, 더 받을 인수가 없을 때까지 이 과정이 이어진다.
여러 인수를 받는 함수에 하나만 전달해 보면 이 점을 확인할 수 있다. {anchorTerm maximum3Type}`#check maximum 3`을 입력하면 {anchorInfo maximum3Type}`maximum 3 : Nat → Nat`이 나오고, {anchorTerm stringAppendHelloType}`#check spaceBetween "Hello "`을 입력하면 {anchorInfo stringAppendHelloType}`spaceBetween "Hello " : String → String`이 나온다.
이렇게 함수를 반환하는 함수로 여러 인수를 받는 함수를 구현하는 방법을 수학자 Haskell Curry의 이름을 따서 *커링*(currying)이라 한다.
함수 타입의 화살표는 오른쪽부터 묶는다. 따라서 {anchorTerm currying}`Nat → Nat → Nat`에 괄호를 명시하면 {anchorTerm currying}`Nat → (Nat → Nat)`가 된다.

## 연습문제
%%%
tag := "function-definition-exercises"
%%%

 * 첫 번째 인수를 두 번째 인수와 세 번째 인수 사이에 넣어 새 문자열을 만드는 함수 {anchorName joinStringsWithEx}`joinStringsWith`를 정의하라. 타입은 {anchorTerm joinStringsWith}`String → String → String → String`이다. {anchorEvalStep joinStringsWithEx 0}`joinStringsWith ", " "one" "and another"`를 평가하면 {anchorEvalStep joinStringsWithEx 1}`"one, and another"`가 나와야 한다.
 * {anchorTerm joinStringsWith}`joinStringsWith ": "`의 타입은 무엇인가? Lean으로 답을 확인하라.
 * 높이, 너비, 깊이가 주어지면 직육면체의 부피를 계산하는 함수 {anchorName volume}`volume`을 정의하라. 타입은 {anchorTerm volume}`Nat → Nat → Nat → Nat`이다.

# 타입 정의하기
%%%
tag := "defining-types"
%%%

타입을 쓰는 대다수 프로그래밍 언어에는 C의 {c}`typedef`처럼 타입에 별칭을 붙이는 수단이 있다.
Lean에서는 타입도 언어의 일급 값이며, 다른 식과 마찬가지로 하나의 식이다.
따라서 정의한 이름은 다른 값을 가리키듯 타입도 가리킬 수 있다.

:::paragraph
예를 들어 매번 {anchorName StringTypeDef}`String`을 입력하기가 번거롭다면 다음처럼 더 짧은 이름 {anchorName StringTypeDef}`Str`을 정의할 수 있다.

```anchor StringTypeDef
def Str : Type := String
```

그러면 다른 정의에 타입을 적을 때 {anchorName StringTypeDef}`String` 대신 {anchorName aStr}`Str`을 쓸 수 있다.

```anchor aStr
def aStr : Str := "This is a string."
```

:::

이렇게 할 수 있는 이유는 Lean에서 타입에도 다른 식과 같은 규칙이 적용되기 때문이다.
타입도 식이고, 식에서 정의된 이름은 그 정의의 본문으로 바꿀 수 있다.
{anchorName aStr}`Str`가 {anchorName Book}`String`을 뜻하도록 정의했으므로 {anchorName aStr}`aStr`의 정의도 올바르다.

## 마주칠 수 있는 메시지
%%%
tag := "abbrev-vs-def"
%%%

:::paragraph
직접 정의한 이름을 타입으로 써 보다 보면 Lean이 정수 리터럴의 오버로딩을 처리하는 방식 때문에 조금 까다로운 경우가 생긴다.
{anchorName NaturalNumberTypeDef}`Nat`이라는 이름이 너무 짧다면 다음처럼 더 긴 이름 {anchorName NaturalNumberTypeDef}`NaturalNumber`를 정의할 수 있다.

```anchor NaturalNumberTypeDef
def NaturalNumber : Type := Nat
```

그런데 정의의 타입 자리에 {anchorName NaturalNumberTypeDef}`Nat` 대신 {anchorName NaturalNumberTypeDef}`NaturalNumber`를 쓰면 기대한 대로 동작하지 않는다.
예를 들어 다음 정의를 보자.

```anchor thirtyEight
def thirtyEight : NaturalNumber := 38
```

다음과 같은 오류가 난다.

```anchorError thirtyEight
failed to synthesize instance of type class
  OfNat NaturalNumber 38
numerals are polymorphic in Lean, but the numeral `38` cannot be used in a context where the expected type is
  NaturalNumber
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

:::

이 오류는 Lean이 숫자 리터럴의 _오버로딩_을 허용하기 때문에 생긴다.
자연수 리터럴이 뜻을 갖는 새로운 타입이라면, 내장 타입에서처럼 그 타입에도 자연수 리터럴을 쓸 수 있다.
Lean이 이런 기능을 제공하는 까닭은 수학을 편리하게 표현하기 위해서다. 수학에서는 분야에 따라 같은 수 표기를 아주 다른 목적으로 쓴다.
오버로딩을 처리하는 기능은 어떤 해석을 쓸지 찾기에 앞서 정의한 이름을 모두 그 본문으로 바꾸지는 않는다. 그 때문에 위와 같은 오류가 난다.

:::paragraph
한 가지 해결책은 정의의 오른쪽에 {anchorName thirtyEightFixed}`Nat` 타입을 명시하는 것이다. 그러면 {anchorTerm thirtyEightFixed}`38`에는 {anchorName thirtyEightFixed}`Nat`의 오버로딩 규칙이 적용된다.

```anchor thirtyEightFixed
def thirtyEight : NaturalNumber := (38 : Nat)
```

이 정의는 타입 검사도 통과한다. 바로 정의에 따라 {anchorEvalStep NaturalNumberDef 0}`NaturalNumber`와 {anchorEvalStep NaturalNumberDef 1}`Nat`이 같은 타입이기 때문이다!
:::

또 다른 방법은 {anchorName NaturalNumberDef}`NaturalNumber`에 대해서도 {anchorName NaturalNumberDef}`Nat`에서와 똑같이 동작하도록 오버로딩을 정의하는 것이다. 다만 그러려면 Lean의 고급 기능이 필요하다.

:::paragraph
마지막으로 {anchorName NaturalNumberDef}`Nat`의 새 이름을 {kw}`def` 대신 {kw}`abbrev`로 정의할 수도 있다. 그러면 Lean은 오버로딩을 해석할 때 그 이름을 정의의 본문으로 바꿀 수 있다.
{kw}`abbrev`로 작성한 정의는 이 과정에서 항상 펼쳐진다.
예를 들어 다음과 같이 이름을 정의하고

```anchor NTypeDef
abbrev N : Type := Nat
```

이어서 다음과 같이 쓰면

```anchor thirtyNine
def thirtyNine : N := 39
```

Lean이 두 정의를 모두 문제없이 받아들인다.
:::

Lean은 내부적으로 어떤 정의에는 오버로딩을 해석하는 동안 펼쳐도 된다는 표시를 하고, 다른 정의에는 그런 표시를 하지 않는다.
이때 펼칠 수 있는 정의를 *축약 가능한*(reducible) 정의라고 한다.
규모가 큰 프로그램에서도 Lean이 잘 동작하려면 어떤 정의를 펼칠지 제어할 수 있어야 한다. 모든 정의를 끝까지 펼치면 타입이 지나치게 커져 컴퓨터가 처리하는 데 오래 걸리고 사람도 이해하기 어려워질 수 있다.
{kw}`abbrev`로 만든 정의에는 축약 가능하다는 표시가 붙는다.
