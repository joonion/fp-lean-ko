module
public import VersoManual
import FPLean.Examples



open Verso.Genre Manual
open Verso Code External

open FPLean

example_module Examples.Intro

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "식 평가하기" =>
%%%
file := "Evaluating-Expressions"
tag := "evaluating"
%%%


Lean을 배우는 프로그래머가 가장 먼저 이해해야 할 것은 평가가 어떻게 이루어지는가 하는 점이다.
*평가*(evaluation)란 산술에서 하듯이 *식*(expression)의 값을 구하는 과정이다.
예를 들어 $`15 - 6`의 값은 $`9`이고 $`2 × (3 + 1)`의 값은 $`8`이다.
뒤의 식에서는 먼저 $`3 + 1`을 $`4`로 바꾸어 $`2 × 4`를 얻고, 다시 계산해 $`8`을 얻는다.
수학식에 *변수*(variable)가 들어갈 때도 있다. $`x`의 값이 얼마인지 알아야 $`x + 1`의 값을 계산할 수 있다.
Lean에서 프로그램은 기본적으로 식이다. 따라서 계산을 이해하는 출발점은 식을 평가해 그 값을 구한다고 생각하는 것이다.

대다수 프로그래밍 언어는 *명령형 프로그래밍*(imperative programming) 언어다. 이런 언어에서 프로그램은 결과를 얻기 위해 차례로 실행해야 하는 일련의 문장으로 이루어진다.
프로그램이 메모리의 내용을 바꿀 수 있으므로 같은 변수라도 실행 시점에 따라 가리키는 값이 달라질 수 있다.
이런 *변경 가능한 상태*(mutable state) 외에도 프로그램은 파일 삭제, 외부로의 네트워크 연결, 예외 던지기와 처리, 데이터베이스에서 데이터 읽기 등 여러 부수 효과를 일으킬 수 있다.
‘부수 효과’는 프로그램에서 일어날 수 있는 일 가운데 수학식을 평가하는 모형으로 설명할 수 없는 일을 통틀어 가리킨다.

반면 Lean 프로그램은 수학식과 같은 방식으로 동작한다.
변수에 한 번 값을 주면 다른 값을 다시 대입할 수 없다. 식을 평가하는 것만으로는 부수 효과가 일어나지 않는다.
두 식의 값이 같다면 한 식을 다른 식으로 바꾸어도 프로그램의 계산 결과는 같다.
물론 Lean으로도 콘솔에 {lit}`Hello, world!`를 출력할 수 있다. 다만 Lean을 사용할 때 입출력이 차지하는 비중은 명령형 언어에서만큼 크지 않다.
따라서 이 장에서는 Lean과 상호작용하면서 식을 평가하는 방법에 집중하고, 다음 장에서 {lit}`Hello, world!` 프로그램을 작성하고 컴파일하고 실행하는 방법을 다룬다.

:::paragraph
식을 평가하려면 편집기에서 식 앞에 {kw}`#eval`을 적는다. 그러면 편집기에 결과가 표시된다.
보통 {kw}`#eval`에 커서를 두거나 마우스 포인터를 올리면 결과를 확인할 수 있다.
예를 들어 다음 명령을 입력해 보자.

```anchor threeEval
#eval 1 + 2
```

결과는 다음과 같다.

```anchorInfo threeEval
3
```

:::

:::paragraph
Lean은 산술 연산에서 통상적인 *연산자의 우선순위*(operator precedence)와 *결합 방향*(associativity)을 따른다. 예를 들어 다음 식을 평가해 보자.

```anchor orderOfOperations
#eval 1 + 2 * 5
```

따라서 값은 {anchorInfo orderOfOperations}`11`이며, {anchorInfo orderOfOperationsWrong}`15`가 아니다.

:::

:::paragraph
일반적인 수학 표기와 대다수 프로그래밍 언어에서는 함수를 인수에 적용할 때 {lit}`f(x)`처럼 괄호를 쓴다. Lean에서는 {lit}`f x`처럼 함수 옆에 인수를 적기만 하면 된다.
*함수 적용*(function application)은 가장 자주 하는 연산 가운데 하나이므로 표기를 간결하게 유지하면 편리하다.
예를 들어 다음은 다른 언어에서 흔히 볼 수 있는 표기다.

```
#eval String.append("Hello, ", "Lean!")
```

Lean에서 {anchorInfo stringAppendHello}`"Hello, Lean!"`을 계산하려면 다음과 같이 쓴다.

```anchor stringAppendHello
#eval String.append "Hello, " "Lean!"
```

함수 옆에 두 인수를 공백으로 구분해 적었다.

:::


:::paragraph
산술식 {anchorTerm orderOfOperationsWrong}`(1 + 2) * 5`에서 연산 순서 때문에 괄호가 필요하듯이, 다른 함수를 호출해 인수를 계산할 때도 괄호가 필요하다. 다음 예를 보자.

```anchor stringAppendNested
#eval String.append "great " (String.append "oak " "tree")
```

괄호가 없으면 Lean은 두 번째 {moduleTerm (anchor := stringAppendNested)}`String.append`를 {moduleTerm (anchor := stringAppendNested)}`"oak "`와 {moduleTerm (anchor := stringAppendNested)}`"tree"`를 인수로 받는 함수가 아니라 첫 번째 함수의 인수로 해석한다.
안쪽 {anchorTerm stringAppendNested}`String.append` 호출의 값을 먼저 구한 다음, 그 값을 {moduleTerm (anchor := stringAppendNested)}`"great "` 뒤에 붙여 최종 결과 {anchorInfo stringAppendNested}`"great oak tree"`를 얻는다.

:::

:::paragraph
명령형 언어는 흔히 두 가지 조건 구문을 제공한다. 조건문은 불리언 값에 따라 어느 명령을 실행할지 정하고, *조건식*(conditional expression)은 불리언 값에 따라 두 식 가운데 어느 식을 평가할지 정한다.
예를 들어 C와 C++에서는 {c}`if`와 {c}`else`로 조건문을 쓴다. 조건식에는 삼항 연산자를 써서 {c}`?`와 {c}`:`로 조건과 두 분기를 구분한다.
Python에서 조건문은 {python}`if`로 시작하고, 조건식은 중간에 {python}`if`를 넣는다.
Lean은 식을 중심으로 하는 함수형 언어이므로 조건문 없이 조건식만 쓴다.
조건식을 쓸 때는 {kw}`if`, {kw}`then`, {kw}`else`를 사용한다.
예를 들어 다음 식을 평가해 보자.

```anchorEvalStep stringAppend 0
String.append "it is " (if 1 > 2 then "yes" else "no")
```

조건을 평가하면 다음 식을 얻는다.

```anchorEvalStep stringAppend 1
String.append "it is " (if false then "yes" else "no")
```

이제 조건에 맞는 분기를 선택한다.

```anchorEvalStep stringAppend 2
String.append "it is " "no"
```

마지막으로 이 식을 평가하면 {anchorEvalStep stringAppend 3}`"it is no"`를 얻는다.


:::


:::paragraph
평가 과정을 간결하게 나타내려고 다음과 같이 각 단계를 화살표로 연결해 쓰기도 한다.

```anchorEvalSteps stringAppend
String.append "it is " (if 1 > 2 then "yes" else "no")
===>
String.append "it is " (if false then "yes" else "no")
===>
String.append "it is " "no"
===>
"it is no"
```
:::


# 마주칠 수 있는 메시지
%%%
tag := "evaluating-messages"
%%%

:::paragraph
함수 적용에 필요한 인수를 빠뜨린 채 Lean에 평가를 요청하면 오류 메시지가 나온다. 다음 예를 보자.

```anchor stringAppendReprFunction
#eval String.append "it is "
```

다음과 같이 제법 긴 오류 메시지가 나온다.

```anchorError stringAppendReprFunction
Could not synthesize a `ToExpr`, `Repr`, or `ToString` instance for type
  String → String
```

:::

Lean에서 함수에 일부 인수만 전달하면 나머지 인수를 기다리는 새 함수를 반환한다. Lean은 함수 자체를 화면에 표시할 수 없으므로 그 값을 보여 달라고 하면 이렇게 오류를 보고한다.

# 연습문제
%%%
tag := "evaluating-exercises"
%%%

다음 식의 값은 각각 무엇인가? 먼저 손으로 계산한 다음 Lean에 입력해 답을 확인하라.

 * {anchorTerm evalEx}`42 + 19`
 * {anchorTerm evalEx}`String.append "A" (String.append "B" "C")`
 * {anchorTerm evalEx}`String.append (String.append "A" "B") "C"`
 * {anchorTerm evalEx}`if 3 == 3 then 5 else 7`
 * {anchorTerm evalEx}`if 3 == 4 then "equal" else "not equal"`
