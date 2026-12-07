module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

example_module Examples.Intro

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"


#doc (Manual) "타입" =>
%%%
tag := "getting-to-know-types"
file := "Types"
%%%

*타입*(type)은 프로그램이 어떤 값을 계산할 수 있는지에 따라 프로그램을 분류한다. 타입은 프로그램에서 여러 역할을 한다.

 1. 컴파일러는 타입을 보고 값을 메모리에 어떻게 표현할지 결정한다.

 2. 타입은 함수의 입력과 출력에 대한 간단한 *명세*(specification) 역할을 한다. 프로그래머는 이 명세로 다른 사람에게 의도를 전달하고, 컴파일러는 프로그램이 명세를 따르는지 확인한다.

 3. 숫자를 문자열에 더하는 것 같은 실수를 미리 막아 준다. 그만큼 프로그램에 필요한 테스트도 줄어든다.

 4. Lean 컴파일러는 타입을 활용해 보조 코드를 자동으로 생성한다. 덕분에 프로그래머가 반복해서 작성할 코드가 줄어든다.

Lean의 *타입 체계*(type system)는 표현력이 특히 뛰어나다.
“이 정렬 함수가 반환하는 값은 입력의 순열이다”처럼 엄격한 명세도, “이 함수는 인수의 값에 따라 반환 타입이 달라진다”처럼 유연한 명세도 타입으로 표현할 수 있다.
타입 체계 자체를 수학 정리를 증명하는 데 필요한 기능을 갖춘 논리 체계로 쓸 수도 있다.
이처럼 표현력이 뛰어나도 간단한 타입은 여전히 필요하다. 고급 기능을 쓰려면 먼저 간단한 타입부터 이해해야 한다.

:::paragraph
Lean에서 모든 프로그램에는 타입이 있어야 한다. 특히 어떤 식이든 평가하기 전에 타입이 정해져야 한다.
지금까지의 예에서는 Lean이 스스로 타입을 알아낼 수 있었다. 이를 *타입 추론*(type inference)이라 한다. 때로는 직접 타입을 알려 주어야 한다. 다음처럼 식을 괄호로 감싸고 콜론 뒤에 타입을 적는다. 이를 *타입 명시*(type annotation)라 한다.

```anchor onePlusTwoEval
#eval (1 + 2 : Nat)
```


여기서 {anchorName onePlusTwoEval}`Nat`은 *자연수*(natural number)의 타입이다. 자연수는 임의 정밀도의 부호 없는 정수다.
Lean에서 음이 아닌 정수 리터럴의 기본 타입은 {anchorName onePlusTwoEval}`Nat`이다.
이 기본 타입이 늘 가장 적합한 것은 아니다.
C에서 부호 없는 정수끼리 빼면 결과가 0보다 작아져야 할 때 *언더플로*(underflow)가 일어나 표현 가능한 가장 큰 수 쪽으로 값이 돌아간다.
반면 {anchorName onePlusTwoEval}`Nat`은 아무리 큰 부호 없는 수도 표현할 수 있으므로 돌아갈 최댓값이 없다.
그래서 {anchorName onePlusTwoEval}`Nat`의 뺄셈에서는 결과가 음수여야 할 때 {anchorName Nat}`zero`를 반환한다.
예를 들어 다음 식을 평가해 보자.

```anchor oneMinusTwoEval
#eval (1 - 2 : Nat)
```

결과는 {lit}`-1`이 아니라 {anchorInfo oneMinusTwoEval}`0`이다. 음의 정수까지 표현하려면 다음처럼 타입을 직접 지정한다.

```anchor oneMinusTwoIntEval
#eval (1 - 2 : Int)
```

이 타입으로 계산하면 예상대로 결과가 {anchorInfo oneMinusTwoIntEval}`-1`이다.
:::

:::paragraph
식을 평가하지 않고 타입만 확인하려면 {kw}`#eval` 대신 {kw}`#check`를 쓴다. 다음 명령을 보자.

```anchor oneMinusTwoIntType
#check (1 - 2 : Int)
```

Lean은 뺄셈을 수행하지 않고 {anchorInfo oneMinusTwoIntType}`1 - 2 : Int`라고 알려 준다.
:::

:::paragraph
프로그램에 타입을 부여할 수 없으면 {kw}`#check`와 {kw}`#eval` 모두 오류를 보고한다. 예를 들어 다음 명령을 입력해 보자.

```anchor stringAppendList
#check String.append ["hello", " "] "world"
```

다음 오류 메시지가 나온다.

```anchorError stringAppendList
Application type mismatch: The argument
  ["hello", " "]
has type
  List String
but is expected to have type
  String
in the application
  String.append ["hello", " "]
```

{anchorName stringAppendList}`String.append`의 첫 번째 인수로 문자열이 와야 하는데 문자열 리스트를 전달했기 때문이다.
:::
