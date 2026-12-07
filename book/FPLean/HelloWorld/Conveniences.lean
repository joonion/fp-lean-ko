module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "FelineLib"


#doc (Manual) "그 밖의 편의 기능" =>
%%%
file := "Additional-Conveniences"
tag := "hello-world-conveniences"
%%%

# 중첩 작업
%%%
tag := "nested-actions"
%%%

:::paragraph
{lit}`feline`의 여러 함수에는 같은 패턴이 반복된다. {anchorName dump}`IO` 작업의 결과에 이름을 붙인 뒤 그 이름을 곧바로 한 번만 사용한다.
예를 들어 {moduleName}`dump`의 다음 부분을 보자.
```anchor dump
partial def dump (stream : IO.FS.Stream) : IO Unit := do
  let buf ← stream.read bufsize
  if buf.isEmpty then
    pure ()
  else
    let stdout ← IO.getStdout
    stdout.write buf
    dump stream
```

여기서 {moduleName (anchor:=stdoutBind)}`stdout`이 그런 이름이다.
```anchor stdoutBind
    let stdout ← IO.getStdout
    stdout.write buf
```

{moduleName}`fileStream`에도 비슷한 코드가 있다.
```anchor fileExistsBind
  let fileExists ← filename.pathExists
  if not fileExists then
```
:::

:::paragraph
Lean이 {moduleTerm}`do` 블록을 컴파일할 때 소괄호 바로 안쪽에 왼쪽 화살표가 있는 식을 만나면 그 작업을 가장 가까운 바깥 {moduleTerm}`do` 블록으로 끌어올리고 결과에 고유한 이름을 붙인다.
원래 식이 있던 자리에는 그 이름이 들어간다.
따라서 {moduleName (module := Examples.Cat)}`dump`를 다음처럼 쓸 수도 있다.

```anchor dump (module:=Examples.Cat)
partial def dump (stream : IO.FS.Stream) : IO Unit := do
  let buf ← stream.read bufsize
  if buf.isEmpty then
    pure ()
  else
    (← IO.getStdout).write buf
    dump stream
```

이렇게 작성한 {anchorName dump (module := Examples.Cat)}`dump`에는 한 번만 쓸 이름을 도입할 필요가 없어 프로그램이 훨씬 간결해질 수 있다.
이처럼 Lean이 다른 식 안에서 끌어올리는 {moduleName (module := Examples.Cat)}`IO` 작업을 *중첩 작업*(nested action)이라고 한다.
:::

:::paragraph
같은 방법으로 {moduleName (module := Examples.Cat)}`fileStream`도 간결하게 쓸 수 있다.

```anchor fileStream (module := Examples.Cat)
def fileStream (filename : System.FilePath) : IO (Option IO.FS.Stream) := do
  if not (← filename.pathExists) then
    (← IO.getStderr).putStrLn s!"File not found: {filename}"
    pure none
  else
    let handle ← IO.FS.Handle.mk filename IO.FS.Mode.read
    pure (some (IO.FS.Stream.ofHandle handle))
```

이 예에서는 중첩 작업으로 지역 이름 {anchorName fileStream (module := Examples.Cat)}`handle`도 없앨 수 있지만 그러면 식이 길고 복잡해진다.
중첩 작업을 쓰는 편이 좋을 때가 많지만 중간 결과에 이름을 붙이는 편이 나을 때도 있다.
:::

다만 중첩 작업은 바깥 {moduleTerm (module := Examples.Cat)}`do` 블록의 {moduleName (module := Examples.Cat)}`IO` 작업을 짧게 적는 표기라는 점을 기억하자.
작업의 부수 효과는 여전히 같은 순서로 일어나며, 식을 평가하는 도중에 끼어들어 실행되지 않는다.
따라서 {kw}`if`의 분기 안에 쓴 중첩 작업을 조건문 바깥으로 끌어올릴 수 없다.

어디서 혼동이 생길 수 있는지 보자. 다음 보조 정의들은 실행되었다는 사실을 외부에 알린 뒤 데이터를 반환한다.

```anchor getNumA (module := Examples.Cat)
def getNumA : IO Nat := do
  (← IO.getStdout).putStrLn "A"
  pure 5
```

```anchor getNumB (module := Examples.Cat)
def getNumB : IO Nat := do
  (← IO.getStdout).putStrLn "B"
  pure 7
```

실제로는 사용자 입력을 검증하거나 데이터베이스를 읽거나 파일을 여는 더 복잡한 {anchorName getNumB (module:=Examples.Cat)}`IO` 코드가 이 자리에 올 수 있다.

수 A가 5이면 {moduleTerm (module := Examples.Cat)}`0`을, 그렇지 않으면 수 B를 출력하려고 다음처럼 작성했다고 하자.

```anchor testEffects (module := Examples.Cat)
def test : IO Unit := do
  let a : Nat := if (← getNumA) == 5 then 0 else (← getNumB)
  (← IO.getStdout).putStrLn s!"The answer is {a}"
```

이 코드에서 작업을 끌어올리면 다음 프로그램과 같아진다.

```anchor testEffectsExpanded (module := Examples.Cat)
def test : IO Unit := do
  let x ← getNumA
  let y ← getNumB
  let a : Nat := if x == 5 then 0 else y
  (← IO.getStdout).putStrLn s!"The answer is {a}"
```

그러면 {moduleName (module := Examples.Cat)}`getNumA`의 결과가 {moduleTerm (module := Examples.Cat)}`5`인지와 상관없이 {moduleName (module := Examples.Cat)}`getNumB`를 실행하게 된다.
이런 혼동을 막기 위해 {moduleTerm (module := Examples.Cat)}`do` 블록에서 그 자체가 한 문장을 이루지 않는 {kw}`if` 안에는 중첩 작업을 쓸 수 없다. 위 코드를 작성하면 다음 오류 메시지가 나온다.

```anchorError testEffects (module := Examples.Cat)
Nested action `← getNumB` must be nested inside a `do` expression.
```


# {lit}`do` 블록의 배치 바꾸기
%%%
tag := "do-layout-syntax"
%%%

Lean에서 {moduleTerm (module := Examples.Cat)}`do` 식은 공백과 들여쓰기에 따라 해석이 달라진다.
{moduleTerm (module := Examples.Cat)}`do`에 있는 각 {moduleName (module := Examples.Cat)}`IO` 작업과 지역 바인딩은 보통 줄을 바꾸어 시작하며 모두 같은 깊이로 들여쓴다.
{moduleTerm (module := Examples.Cat)}`do`는 거의 언제나 이렇게 작성하는 것이 좋다.
드물지만 공백과 들여쓰기를 직접 제어해야 할 때나 짧은 작업 여럿을 한 줄에 쓰는 편이 편리할 때도 있다.
그때는 줄바꿈 대신 세미콜론을, 들여쓰기 대신 중괄호를 쓸 수 있다.

예를 들어 다음 프로그램은 모두 동등하다.

```anchor helloOne (module := Examples.Cat)
-- This version uses only whitespace-sensitive layout
def main : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout

  stdout.putStrLn "How would you like to be addressed?"
  let name := (← stdin.getLine).trimAscii
  stdout.putStrLn s!"Hello, {name}!"
```

```anchor helloTwo (module := Examples.Cat)
-- This version is as explicit as possible
def main : IO Unit := do {
  let stdin ← IO.getStdin;
  let stdout ← IO.getStdout;

  stdout.putStrLn "How would you like to be addressed?";
  let name := (← stdin.getLine).trimAscii;
  stdout.putStrLn s!"Hello, {name}!"
}
```

```anchor helloThree (module := Examples.Cat)
-- This version uses a semicolon to put two actions on the same line
def main : IO Unit := do
  let stdin ← IO.getStdin; let stdout ← IO.getStdout

  stdout.putStrLn "How would you like to be addressed?"
  let name := (← stdin.getLine).trimAscii
  stdout.putStrLn s!"Hello, {name}!"
```


관례적인 Lean 코드에서는 {moduleTerm (module := Examples.Cat)}`do`와 함께 중괄호를 쓰는 일이 매우 드물다.

# {kw}`#eval`로 {lit}`IO` 작업 실행하기
%%%
tag := "eval-io"
%%%

Lean의 {moduleTerm (module := Examples.Cat)}`#eval` 명령으로는 식을 평가하는 데서 한발 더 나아가 {moduleName (module := Examples.Cat)}`IO` 작업도 실행할 수 있다.
보통 Lean 파일에 {moduleTerm (module := Examples.Cat)}`#eval` 명령을 적으면 Lean은 주어진 식을 평가하고 결과값을 문자열로 바꿔 도움말과 정보 창에 표시한다.
{moduleName (module := Examples.Cat)}`IO` 작업 자체는 문자열로 바꿀 수 없지만 {moduleTerm (module := Examples.Cat)}`#eval`은 오류를 내는 대신 작업을 실행해 부수 효과를 일으킨다.
실행 결과가 {moduleName (module := Examples.Cat)}`Unit` 값인 {moduleTerm (module := Examples.Cat)}`()`이면 결과 문자열을 따로 표시하지 않는다. 결과가 문자열로 변환할 수 있는 다른 타입의 값이면 Lean이 그 값을 보여 준다.

:::paragraph
앞에서 정의한 {moduleName (module := Examples.HelloWorld)}`countdown`과 {moduleName (module := Examples.HelloWorld)}`runActions`을 사용해 다음 식을 평가하면

```anchor evalDoesIO (module := Examples.HelloWorld)
#eval runActions (countdown 3)
```

다음과 같이 출력된다.

```anchorInfo evalDoesIO (module := Examples.HelloWorld)
3
2
1
Blast off!
```
:::

이것은 {moduleName (module := Examples.HelloWorld)}`IO` 작업 자체를 알아보기 어렵게 표시한 것이 아니라 실제로 작업을 실행해서 얻은 출력이다.
즉 {moduleName (module := Examples.HelloWorld)}`IO` 작업에 {moduleTerm (module := Examples.HelloWorld)}`#eval`을 쓰면 주어진 식을 _평가_하고 그 결과인 작업을 _실행_한다.

{moduleTerm (module := Examples.HelloWorld)}`#eval`로 {moduleName (module := Examples.HelloWorld)}`IO` 작업을 간단히 테스트하는 편이 프로그램 전체를 컴파일하고 실행하는 것보다 훨씬 편리할 수 있다.
다만 몇 가지 제약이 있다. 가령 표준 입력을 읽으면 빈 입력만 돌아온다.
또 Lean이 사용자에게 제공하는 진단 정보를 갱신할 때마다 {moduleName (module := Examples.HelloWorld)}`IO` 작업을 다시 실행하는데, 그 시점을 예측하기는 어렵다.
따라서 파일을 읽거나 쓰는 작업이라면 뜻하지 않은 때에 읽기나 쓰기가 일어날 수 있다.
