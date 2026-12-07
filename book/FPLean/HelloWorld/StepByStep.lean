module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "HelloName"

example_module Examples.HelloWorld



#doc (Manual) "한 줄씩 따라가기" =>
%%%
file := "Step-By-Step"
tag := "step-by-step"
%%%

:::paragraph
{moduleTerm}`do` 블록은 한 줄씩 실행할 수 있다. 앞 절에서 작성한 프로그램을 따라가 보자.

```anchor block1
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  stdout.putStrLn "How would you like to be addressed?"
  let input ← stdin.getLine
  let name := input.dropEndWhile Char.isWhitespace
  stdout.putStrLn s!"Hello, {name}!"
```
:::

# 표준 입출력
%%%
tag := "stdio"
%%%

:::paragraph
첫 줄은 {anchor line1}`let stdin ← IO.getStdin`이고, 그 뒤에 남은 코드는 다음과 같다.
```anchor block2
  let stdout ← IO.getStdout
  stdout.putStrLn "How would you like to be addressed?"
  let input ← stdin.getLine
  let name := input.dropEndWhile Char.isWhitespace
  stdout.putStrLn s!"Hello, {name}!"
```
:::

{anchorTerm block2}`←`를 쓰는 {kw}`let` 문장을 실행할 때는 먼저 화살표 오른쪽의 식(여기서는 {moduleTerm}`IO.getStdin`)을 평가한다.
이 식은 변수 하나이므로 그 이름이 가리키는 값을 찾으면 된다. 그 값은 Lean이 기본으로 제공하는 {moduleTerm}`IO` 작업이다.
다음으로 이 {moduleTerm}`IO` 작업을 실행한다. 그 결과는 표준 입력 스트림을 나타내는 {moduleTerm}`IO.FS.Stream` 타입의 값이다.
이제 {moduleTerm}`do` 블록의 나머지 부분에서 화살표 왼쪽의 이름(여기서는 {anchorTerm line1}`stdin`)은 이 표준 입력을 가리킨다.

둘째 줄 {anchor line2}`let stdout ← IO.getStdout`도 마찬가지로 실행한다.
먼저 {moduleTerm}`IO.getStdout`을 평가하면 표준 출력을 반환할 {moduleTerm}`IO` 작업을 얻는다.
그 작업을 실행하면 실제로 표준 출력을 얻는다.
마지막으로 이 값을 {anchorTerm line2}`stdout`이라는 이름에 연결한다. 이 이름은 남은 {moduleTerm}`do` 블록에서 쓸 수 있다.

# 질문하기
%%%
tag := "asking-a-question"
%%%

:::paragraph
{anchorTerm line1}`stdin`과 {anchorTerm line2}`stdout`을 얻었으니 블록에는 질문하고 답을 받는 부분이 남는다.
```anchor block3
  stdout.putStrLn "How would you like to be addressed?"
  let input ← stdin.getLine
  let name := input.dropEndWhile Char.isWhitespace
  stdout.putStrLn s!"Hello, {name}!"
```
:::

남은 블록의 첫 문장 {anchor line3}`stdout.putStrLn "How would you like to be addressed?"`은 식 하나로 이루어져 있다.
이런 문장을 실행하려면 먼저 식을 평가한다.
여기서 {moduleTerm}`IO.FS.Stream.putStrLn`의 타입은 {moduleTerm}`IO.FS.Stream → String → IO Unit`다. 즉 스트림과 문자열을 받아 {moduleTerm}`IO` 작업을 반환하는 함수다.
이 식에서는 {ref "behind-the-scenes"}[점 표기법]으로 함수를 호출한다. 함수에 전달하는 두 인수는 표준 출력 스트림과 문자열이다.
식을 평가한 값은 출력 스트림에 문자열과 줄바꿈 문자를 쓸 {moduleTerm}`IO` 작업이다.
이제 이 작업을 실행하면 문자열과 줄바꿈 문자가 실제로 {anchorTerm setup}`stdout`에 쓰인다.
식 하나로만 이루어진 문장은 새 변수를 도입하지 않는다.

다음 문장은 {anchor line4}`let input ← stdin.getLine`이다.
{moduleTerm}`IO.FS.Stream.getLine`의 타입은 {moduleTerm}`IO.FS.Stream → IO String`이다. 즉 스트림을 받아, 실행하면 문자열을 반환할 {moduleTerm}`IO` 작업을 만드는 함수다.
여기서도 점 표기법을 쓴다.
이 {moduleTerm}`IO` 작업을 실행하면 사용자가 한 줄을 다 입력할 때까지 프로그램이 기다린다.
사용자가 “{lit}`David`”라고 입력했다고 하자.
그러면 {anchorTerm block5}`input`은 입력한 줄 전체인 {lit}`"David\n"`을 가리킨다. 여기서 이스케이프 시퀀스 {lit}`\n`은 줄바꿈 문자를 나타낸다.

```anchor block5
  let name := input.dropEndWhile Char.isWhitespace
  stdout.putStrLn s!"Hello, {name}!"
```

:::paragraph
다음 줄 {anchor line5}`let name := input.dropEndWhile Char.isWhitespace`은 {kw}`let` 문장이다.
이 프로그램의 다른 {kw}`let` 문장과 달리 {anchorTerm line4}`←` 대신 {anchorTerm block5}`:=`를 쓴다.
따라서 오른쪽 식을 평가하기만 한다. 그 값은 {moduleTerm}`IO` 작업일 필요가 없으며, 실행하지도 않는다.
여기서 {moduleName}`String.dropEndWhile`는 문자열과 {ref "string-matching"}[패턴]을 받아 문자열 끝에서 패턴에 일치하는 부분을 모두 잘라 낸 {tech (key := "string slice")}[문자열 슬라이스]를 반환한다.
예를 들어 다음 식을 평가하면

```anchorTerm dropBang (module := Examples.HelloWorld)
#eval "Hello!!!".dropEndWhile (· == '!')
```

다음 결과가 나온다.

```anchorInfo dropBang (module := Examples.HelloWorld)
Hello
```

또 다음 식을 평가하면

```anchorTerm dropNonLetter (module := Examples.HelloWorld)
#eval "Hello...   ".dropEndWhile (fun c => not (c.isAlphanum))
```

다음 결과가 나온다.

```anchorInfo dropNonLetter (module := Examples.HelloWorld)
Hello
```

문자열 오른쪽 끝에서 알파벳 문자나 숫자가 아닌 문자가 모두 사라졌다.
지금 살펴보는 프로그램에서는 입력 문자열 끝에 있는 줄바꿈을 비롯한 공백 문자가 제거된다. 남은 블록에서 {anchorTerm block5}`name`은 그 결과인 {lit}`David`를 가리킨다.
:::

# 사용자에게 인사하기
%%%
tag := "greeting"
%%%

:::paragraph
{moduleTerm}`do` 블록에서 실행할 문장은 이제 하나뿐이다.
```anchor line6
  stdout.putStrLn s!"Hello, {name}!"
```
:::

{anchorTerm line6}`putStrLn`에 전달할 문자열은 문자열 보간으로 만들어지며, 그 값은 {moduleTerm (module := Examples.HelloWorld)}`"Hello, David!"`이다.
이 문장은 식 하나이므로 먼저 식을 평가한다. 그 결과는 문자열과 줄바꿈 문자를 표준 출력에 쓸 {moduleTerm}`IO` 작업이다.
평가가 끝나면 그 {moduleTerm}`IO` 작업을 실행한다. 바로 이때 인사가 화면에 나타난다.

# 값으로 다루는 {lit}`IO` 작업
%%%
tag := "actions-as-values"
%%%


지금까지의 설명만 보면 식을 평가하는 일과 {moduleTerm}`IO` 작업을 실행하는 일을 왜 구별해야 하는지 의아할 수 있다.
작업이 만들어지면 곧바로 실행했기 때문이다.
다른 언어에서처럼 식을 평가할 때 바로 효과를 일으키면 되지 않을까?

이유는 두 가지다.
첫째, 평가와 실행을 분리하면 어느 함수에서 부수 효과가 일어날 수 있는지 프로그램에 명시해야 한다.
효과가 없는 부분은 프로그래머가 머릿속으로 따져 볼 때도, Lean으로 형식적인 증명을 작성할 때도 수학적으로 추론하기가 훨씬 쉽다. 따라서 이 구별은 버그를 예방하는 데 도움이 된다.
둘째, 모든 {moduleTerm}`IO` 작업을 만드는 즉시 실행해야 하는 것은 아니다.
작업을 실행하지 않은 채 그 작업 자체를 가리킬 수 있으므로 일반 함수를 제어 구조로 쓸 수 있다.

:::paragraph
예를 들어 함수 {anchorName twice (module:=Examples.HelloWorld)}`twice`는 {moduleTerm}`IO` 작업을 인수로 받아, 그 작업을 두 번 실행하는 새 작업을 반환한다.

```anchor twice (module := Examples.HelloWorld)
def twice (action : IO Unit) : IO Unit := do
  action
  action
```

다음 작업을 실행해 보자.

```anchorTerm twiceShy (module := Examples.HelloWorld)
twice (IO.println "shy")
```

출력은 다음과 같다.

```anchorInfo twiceShy (module := Examples.HelloWorld)
shy
shy
```

이 방법을 일반화하면 주어진 작업을 원하는 횟수만큼 실행할 수 있다.

```anchor nTimes (module := Examples.HelloWorld)
def nTimes (action : IO Unit) : Nat → IO Unit
  | 0 => pure ()
  | n + 1 => do
    action
    nTimes action n
```
:::

:::paragraph
기저 사례 {moduleTerm (module := Examples.HelloWorld)}`Nat.zero`에서 결과는 {moduleTerm (module := Examples.HelloWorld)}`pure ()`이다.
함수 {moduleTerm (module := Examples.HelloWorld)}`pure`는 부수 효과 없이 {moduleTerm (module := Examples.HelloWorld)}`pure`의 인수를 그대로 반환하는 {moduleTerm (module := Examples.HelloWorld)}`IO` 작업을 만든다. 여기서 인수는 {moduleTerm (module := Examples.HelloWorld)}`Unit`의 생성자다.
{moduleTerm (module := Examples.HelloWorld)}`pure ()`는 아무 일도 하지 않고 특별한 정보도 반환하지 않는다. 그래서 무척 심심해 보이지만, 바로 그 점 때문에 쓸모가 많다.
재귀 단계에서는 {moduleTerm (module := Examples.HelloWorld)}`do` 블록으로 새 작업을 만든다. 이 작업은 {moduleTerm (module := Examples.HelloWorld)}`action`을 실행한 다음 재귀 호출로 얻은 작업을 실행한다.
{anchor nTimes3 (module := Examples.HelloWorld)}`#eval nTimes (IO.println "Hello") 3`을 실행하면 다음과 같이 출력된다.

```anchorInfo nTimes3 (module := Examples.HelloWorld)
Hello
Hello
Hello
```

:::

:::paragraph
{moduleTerm (module := Examples.HelloWorld)}`IO` 작업이 일급 값이므로 함수를 제어 구조로 쓸 수 있을 뿐 아니라, 작업을 자료구조에 저장해 두었다가 나중에 실행할 수도 있다.
예를 들어 함수 {moduleName (module := Examples.HelloWorld)}`countdown`은 {moduleTerm (module := Examples.HelloWorld)}`Nat` 값을 받아, 카운트다운에 나오는 각 {moduleTerm (module := Examples.HelloWorld)}`Nat` 값에 대해 아직 실행하지 않은 {moduleTerm (module := Examples.HelloWorld)}`IO` 작업을 하나씩 담은 리스트를 반환한다.

```anchor countdown (module := Examples.HelloWorld)
def countdown : Nat → List (IO Unit)
  | 0 => [IO.println "Blast off!"]
  | n + 1 => IO.println s!"{n + 1}" :: countdown n
```

이 함수에는 부수 효과가 없으며 아무것도 출력하지 않는다.
가령 함수에 인수를 전달한 다음, 그 결과로 얻은 작업 리스트의 길이를 확인할 수 있다.

```anchor from5  (module := Examples.HelloWorld)
def from5 : List (IO Unit) := countdown 5
```

이 리스트에는 원소가 여섯 개 있다. 양수마다 작업이 하나씩 있고 0에 해당하는 {moduleTerm (module := Examples.HelloWorld)}`"Blast off!"` 출력 작업이 하나 더 있다.

```anchorTerm from5length (module := Examples.HelloWorld)
#eval from5.length
```

```anchorInfo from5length (module := Examples.HelloWorld)
6
```

:::

:::paragraph
{moduleTerm (module := Examples.HelloWorld)}`runActions`는 작업 리스트를 받아 모든 작업을 순서대로 실행하는 작업 하나를 만든다.

```anchor runActions (module := Examples.HelloWorld)
def runActions : List (IO Unit) → IO Unit
  | [] => pure ()
  | act :: actions => do
    act
    runActions actions
```

구조는 본질적으로 {moduleName (module := Examples.HelloWorld)}`nTimes`와 같다. 다만 {moduleName (module := Examples.HelloWorld)}`Nat.succ` 하나마다 같은 작업을 실행하던 자리에 이제 각 {moduleName (module := Examples.HelloWorld)}`List.cons`에 담긴 작업이 들어간다.
마찬가지로 {moduleName (module := Examples.HelloWorld)}`runActions` 자체는 작업을 실행하지 않는다.
이 함수는 리스트의 작업들을 실행할 새 작업을 만든다. 실제로 실행하려면 그 작업을 {moduleName (module := Examples.HelloWorld)}`main`의 일부로 실행되는 자리에 놓아야 한다.

```anchor main (module := Examples.HelloWorld)
def main : IO Unit := runActions from5
```

프로그램을 실행하면 다음과 같이 출력된다.

```commands countdownFromFive ""
$ countdown
5
4
3
2
1
Blast off!
```

:::

:::paragraph
실행할 때 무슨 일이 일어날까?
첫 단계는 {moduleName (module := Examples.HelloWorld)}`main`을 평가하는 것이다. 그 과정은 다음과 같다.

```anchorEvalSteps evalMain  (module := Examples.HelloWorld)
main
===>
runActions from5
===>
runActions (countdown 5)
===>
runActions
  [IO.println "5",
   IO.println "4",
   IO.println "3",
   IO.println "2",
   IO.println "1",
   IO.println "Blast off!"]
===>
do IO.println "5"
   IO.println "4"
   IO.println "3"
   IO.println "2"
   IO.println "1"
   IO.println "Blast off!"
   pure ()
```

그 결과로 얻은 {moduleTerm (module := Examples.HelloWorld)}`IO` 작업은 {moduleTerm (module := Examples.HelloWorld)}`do` 블록이다.
이제 {moduleTerm (module := Examples.HelloWorld)}`do` 블록의 각 단계를 하나씩 실행하면 예상한 출력이 나온다.
마지막 단계 {moduleTerm (module := Examples.HelloWorld)}`pure ()`은 아무 효과도 일으키지 않는다. {moduleTerm (module := Examples.HelloWorld)}`runActions`의 정의에 기저 사례가 필요해서 들어 있을 뿐이다.
:::

# 연습문제
%%%
tag := "step-by-step-exercise"
%%%

:::paragraph
다음 프로그램의 실행 과정을 종이에 한 단계씩 적어 보라.

```anchor ExMain (module := Examples.HelloWorld)
def main : IO Unit := do
  let englishGreeting := IO.println "Hello!"
  IO.println "Bonjour!"
  englishGreeting
```

각 단계에서 식을 평가하는지 {moduleTerm (module := Examples.HelloWorld)}`IO` 작업을 실행하는지 구별하라.
{moduleTerm (module := Examples.HelloWorld)}`IO` 작업을 실행해 부수 효과가 일어날 때마다 어떤 효과인지 기록하라.
그런 다음 Lean으로 프로그램을 실행해 부수 효과에 대한 예상이 맞았는지 확인하라.
:::
