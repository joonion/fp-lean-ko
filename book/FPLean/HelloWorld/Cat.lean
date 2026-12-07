module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "FelineLib"

example_module Examples.Cat

#doc (Manual) "실습 예제: {lit}`cat`" =>
%%%
file := "Worked-Example___--cat"
tag := "example-cat"
%%%

유닉스 표준 유틸리티 {lit}`cat`은 명령줄 옵션 뒤에 입력 파일을 0개 이상 받는다.
파일을 하나도 지정하지 않거나 파일 이름 자리에 대시({lit}`-`)를 쓰면 해당 입력은 파일 대신 표준 입력에서 읽는다.
각 입력의 내용은 주어진 순서대로 표준 출력에 쓴다.
지정한 파일이 없으면 *표준 오류*(standard error)에 그 사실을 알리고, {lit}`cat`은 남은 입력을 계속 이어 붙인다.
입력 파일 중 하나라도 없으면 0이 아닌 종료 코드를 반환한다.

이 절에서는 {lit}`cat`을 단순화한 프로그램 {lit}`feline`을 작성한다.
흔히 쓰는 {lit}`cat`과 달리 {lit}`feline`에는 줄 번호를 붙이거나, 출력되지 않는 문자를 표시하거나, 도움말을 보여 주는 명령줄 옵션이 없다.
또 터미널 장치에 연결된 표준 입력은 두 번 이상 읽을 수 없다.

이 절은 직접 따라 해 보면 가장 많이 배울 수 있다.
예제 코드를 복사해 붙여 넣어도 괜찮지만, 손으로 입력하면 더 좋다.
코드를 입력하는 과정에 익숙해지고, 실수를 고치고, 컴파일러의 피드백을 해석하는 법도 익힐 수 있다.

# 시작하기
%%%
tag := "example-cat-start"
%%%

{lit}`feline`을 구현하려면 먼저 패키지를 만들고 코드를 어디에 둘지 정한다.
프로그램이 단순하므로 여기서는 코드를 모두 {lit}`Main.lean`에 둔다.
우선 {lit}`lake new feline`을 실행한다. Lake 설정 파일에서 라이브러리 선언을 없애고, 자동 생성된 라이브러리 코드와 {lit}`Main.lean`에서 이를 참조하는 부분을 삭제한다.
그러면 {lit}`lakefile.toml`의 내용은 다음과 같아야 한다.

```plainFile "feline/1/lakefile.toml"
name = "feline"
version = "0.1.0"
defaultTargets = ["feline"]

[[lean_exe]]
name = "feline"
root = "Main"
```

{lit}`Main.lean`의 내용은 대략 다음과 같다.
```plainFile "feline/1/Main.lean"
def main : IO Unit :=
  IO.println s!"Hello, cats!"
```
또 다른 방법으로 {lit}`lake new feline exe`를 실행하면 {lit}`lake`가 처음부터 라이브러리 부분이 없는 템플릿을 사용하므로 파일을 수정할 필요가 없다.

{command feline1 "feline/1"}`lake build`를 실행해 코드가 빌드되는지 확인하라.


# 스트림 이어 붙이기
%%%
tag := "example-cat-streams"
%%%

프로그램의 뼈대를 빌드했으니 이제 실제 코드를 작성해 보자.
{lit}`cat`은 {lit}`/dev/random`처럼 끝이 없는 입출력 스트림에도 쓸 수 있어야 한다. 따라서 입력을 통째로 메모리에 읽어 들인 뒤에야 출력하는 방식은 쓸 수 없다.
그렇다고 한 문자씩 처리하면 답답할 만큼 느리다.
연속된 데이터를 한 블록씩 한꺼번에 읽고 읽은 블록을 차례로 표준 출력에 보내는 편이 낫다.

먼저 한 번에 읽을 블록의 크기를 정한다.
이 구현에서는 단순하게 20킬로바이트라는 비교적 작은 블록을 쓴다.
{anchorName bufsize}`USize`는 C의 {c}`size_t`와 비슷하다. 유효한 배열 크기라면 무엇이든 표현할 수 있을 만큼 큰 부호 없는 정수 타입이다.
```module (anchor:=bufsize)
def bufsize : USize := 20 * 1024
```


## 스트림
%%%
tag := "streams"
%%%

{lit}`feline`의 주된 일은 {anchorName dump}`dump`가 맡는다. 입력이 끝날 때까지 한 블록씩 읽어 표준 출력에 쓴다.
{anchorName dump}`read`가 빈 바이트 배열을 반환하면 입력이 끝났다는 뜻이다.
```module (anchor:=dump)
partial def dump (stream : IO.FS.Stream) : IO Unit := do
  let buf ← stream.read bufsize
  if buf.isEmpty then
    pure ()
  else
    let stdout ← IO.getStdout
    stdout.write buf
    dump stream
```

{anchorName dump}`dump`는 인수보다 작다는 것이 바로 드러나지 않는 입력에 대해 재귀 호출을 하므로 {anchorTerm dump}`partial`로 선언한다.
함수를 부분 함수로 선언하면 Lean은 종료 증명을 요구하지 않는다.
대신 *부분 함수*(partial function)는 올바름을 증명하기가 훨씬 어렵다. Lean의 논리 안에서 무한 루프를 허용하면 논리의 건전성이 깨지기 때문이다.
그런데 이 함수가 언제나 종료한다고 증명할 방법은 애초에 없다. {lit}`/dev/random`처럼 끝없는 입력을 주면 {anchorName dump}`dump`는 실제로 종료하지 않는다.
이런 경우에는 함수를 {anchorTerm dump}`partial`로 선언할 수밖에 없다.

{anchorName dump}`IO.FS.Stream`은 POSIX 스트림을 나타내는 타입이다.
내부적으로는 POSIX 스트림의 연산마다 필드가 하나씩 있는 구조체로 표현한다.
각 연산은 해당 동작을 제공하는 입출력 작업으로 표현한다.

```anchor Stream (module := Examples.Cat)
structure Stream where
  flush   : IO Unit
  read    : USize → IO ByteArray
  write   : ByteArray → IO Unit
  getLine : IO String
  putStr  : String → IO Unit
  isTty   : BaseIO Bool
```

{anchorName Stream (module:=Examples.Cat)}`BaseIO`는 실행 중 오류를 배제한 {anchorName Stream (module:=Examples.Cat)}`IO`의 변형이다.
Lean 컴파일러에는 표준 입력, 표준 출력, 표준 오류에 해당하는 스트림을 얻는 {anchorName Stream (module:=Examples.Cat)}`IO` 작업들이 있다. {anchorName dump}`dump`에서 호출하는 {anchorName dump}`IO.getStdout`이 그 예다.
일반 정의 대신 {anchorName Stream (module:=Examples.Cat)}`IO` 작업을 쓰는 이유는 프로세스 안에서 이런 표준 POSIX 스트림을 바꿀 수 있기 때문이다. 예를 들어 {anchorName dump}`IO.FS.Stream`을 직접 정의하면 프로그램의 출력을 문자열에 모으기가 쉽다.

{anchorName dump}`dump`의 제어 흐름은 사실상 {lit}`while` 루프다.
{anchorName dump}`dump`를 호출했을 때 스트림이 이미 파일 끝에 도달했다면 {anchorTerm dump}`pure ()`이 {anchorName dump}`Unit`의 생성자를 반환해 함수를 끝낸다.
파일 끝이 아니면 한 블록을 읽어 그 내용을 {anchorName dump}`stdout`에 쓰고, {anchorName dump}`dump`가 곧바로 자기 자신을 호출한다.
{anchorTerm dump}`stream.read`가 파일 끝을 뜻하는 빈 바이트 배열을 반환할 때까지 재귀 호출이 이어진다.

{anchorName dump}`dump`에서처럼 {kw}`if` 식이 {kw}`do` 블록의 문장으로 쓰이면 {kw}`if`의 분기마다 {kw}`do`가 암시적으로 붙는다.
다시 말해 {kw}`else` 뒤에 나열한 단계들은 맨 앞에 {kw}`do`를 쓴 것처럼 차례대로 실행할 {anchorName dump}`IO` 작업들로 취급한다.
{kw}`if` 분기에서 {kw}`let`으로 도입한 이름은 그 분기 안에서만 보이고 {kw}`if` 바깥에서는 쓸 수 없다.

{anchorName dump}`dump`를 호출할 때는 스택 공간이 바닥날 염려가 없다. 함수의 맨 마지막 단계가 재귀 호출이며, 그 결과에 다른 계산을 하지 않고 그대로 반환하기 때문이다.
이런 재귀를 *꼬리 재귀*(tail recursion)라고 하며, {ref "tail-recursion"}[책 뒷부분]에서 더 자세히 다룬다.
컴파일한 코드가 이전 호출의 상태를 보관할 필요가 없으므로 Lean 컴파일러는 재귀 호출을 점프 명령으로 바꿀 수 있다.

{lit}`feline`이 표준 입력을 표준 출력으로 보내는 일만 한다면 {anchorName dump}`dump`만으로 충분하다.
하지만 명령줄 인수로 주어진 파일을 열어 그 내용도 출력해야 한다.
인수가 실제로 있는 파일의 이름이면 {anchorName fileStream}`fileStream`은 그 내용을 읽을 수 있는 스트림을 반환한다.
해당하는 파일이 없으면 {anchorName fileStream}`fileStream`은 오류를 출력하고 {anchorName fileStream}`none`을 반환한다.
```module (anchor:=fileStream)
def fileStream (filename : System.FilePath) : IO (Option IO.FS.Stream) := do
  let fileExists ← filename.pathExists
  if not fileExists then
    let stderr ← IO.getStderr
    stderr.putStrLn s!"File not found: {filename}"
    pure none
  else
    let handle ← IO.FS.Handle.mk filename IO.FS.Mode.read
    pure (some (IO.FS.Stream.ofHandle handle))
```

파일을 스트림으로 여는 데는 두 단계가 필요하다.
먼저 읽기 모드로 파일을 열어 *파일 핸들*(file handle)을 만든다.
Lean의 파일 핸들은 운영 체제의 *파일 디스크립터*(file descriptor)를 추적한다.
파일 핸들 값을 가리키는 참조가 하나도 남지 않으면 *종료 처리 함수*(finalizer)가 파일 디스크립터를 닫는다.
다음으로 {anchorName fileStream}`IO.FS.Stream.ofHandle`을 써서 파일 핸들에 POSIX 스트림과 같은 인터페이스를 부여한다. 이 함수는 {anchorName Names}`Stream` 구조체의 각 필드를 파일 핸들에 대해 해당 연산을 수행하는 {anchorName fileStream}`IO` 작업으로 채운다.

## 입력 처리하기
%%%
tag := "handling-input"
%%%

{lit}`feline`의 주 루프는 또 다른 꼬리 재귀 함수 {anchorName process}`process`이다.
입력 중 하나라도 읽지 못했을 때 0이 아닌 종료 코드를 반환하기 위해, {anchorName process}`process`는 프로그램 전체의 현재 종료 코드를 나타내는 인수 {anchorName process}`exitCode`를 받는다.
처리할 입력 파일 목록도 인수로 받는다.
```module (anchor:=process)
def process (exitCode : UInt32) (args : List String) : IO UInt32 := do
  match args with
  | [] => pure exitCode
  | "-" :: args =>
    let stdin ← IO.getStdin
    dump stdin
    process exitCode args
  | filename :: args =>
    let stream ← fileStream ⟨filename⟩
    match stream with
    | none =>
      process 1 args
    | some stream =>
      dump stream
      process exitCode args
```

{kw}`if`에서와 마찬가지로 {kw}`do` 블록의 문장으로 쓰인 {kw}`match`의 각 분기에도 {kw}`do`가 암시적으로 붙는다.

가능한 경우는 셋이다.
처리할 파일이 더 없으면 {anchorName process}`process`가 현재 오류 코드를 그대로 반환한다.
파일 이름으로 {anchorTerm process}`"-"`가 주어지면 {anchorName process}`process`가 표준 입력의 내용을 출력한 뒤 남은 파일 이름들을 처리한다.
마지막은 실제 파일 이름이 주어진 경우다. 이때는 {anchorName process}`fileStream`으로 파일을 POSIX 스트림으로 열어 본다.
{anchorName Names}`FilePath`는 문자열 하나를 담는 구조체이므로 인수를 {lit}`⟨ ... ⟩`로 감싼다.
파일을 열 수 없으면 건너뛰고 {anchorName process}`process`를 재귀 호출할 때 종료 코드를 {anchorTerm process}`1`로 설정한다.
열 수 있으면 내용을 출력하고, {anchorName process}`process`를 재귀 호출할 때 종료 코드를 그대로 둔다.

{anchorName process}`process`는 구조적으로 재귀하므로 {kw}`partial`로 표시할 필요가 없다.
재귀 호출마다 입력 리스트의 꼬리를 전달하며 Lean의 모든 리스트는 유한하다.
따라서 {anchorName process}`process`의 재귀 호출 때문에 프로그램이 종료하지 않는 일은 없다.

## 주 프로그램
%%%
tag := "example-cat-main"
%%%

마지막 단계는 {anchorName main}`main` 작업을 작성하는 일이다.
앞선 예제와 달리 {lit}`feline`에서 {anchorName main}`main`은 함수다.
Lean에서 {anchorName main}`main`은 다음 세 타입 중 하나를 가질 수 있다.
 * {anchorTerm Names}`main : IO Unit`은 명령줄 인수를 읽을 수 없고 항상 종료 코드 {anchorTerm Names}`0`으로 성공을 알리는 프로그램에 해당한다.
 * {anchorTerm Names}`main : IO UInt32`는 C의 {c}`int main(void)`에 대응한다. 인수를 받지 않고 종료 코드를 반환하는 프로그램에 쓴다.
 * {anchorTerm Names}`main : List String → IO UInt32`는 C의 {c}`int main(int argc, char **argv)`에 대응한다. 인수를 받고 성공이나 실패를 알리는 프로그램에 쓴다.

인수가 없으면 {lit}`feline`은 {anchorTerm main}`"-"` 인수 하나를 받은 것처럼 표준 입력을 읽어야 한다.
인수가 있으면 받은 순서대로 처리한다.
```module (anchor:=main)
def main (args : List String) : IO UInt32 :=
  match args with
  | [] => process 0 ["-"]
  | _ =>  process 0 args
```

# 야옹!
%%%
tag := "example-cat-running"
%%%

:::paragraph
{lit}`feline`이 잘 동작하는지 확인하려면 먼저 {command feline2 "feline/2"}`lake build`로 빌드한다.
인수 없이 실행하면 표준 입력에서 받은 내용을 그대로 출력해야 한다.
다음 명령을 실행해 보자.
```command feline2 "feline/2" (shell := true)
echo "It works!" | lake exe feline
```
출력은 {commandOut feline2}`echo "It works!" | lake exe feline`이어야 한다.
:::

:::paragraph
둘째, 파일을 인수로 주면 그 내용을 출력해야 한다.
{lit}`test1.txt`의 내용이 다음과 같고,
```plainFile "feline/2/test1.txt"
It's time to find a warm spot
```

{lit}`test2.txt`의 내용이 다음과 같다고 하자.
```plainFile "feline/2/test2.txt"
and curl up!
```

이때 다음 명령을 실행하면

{command feline2 "feline/2" "lake exe feline test1.txt test2.txt"}

출력은 다음과 같아야 한다.
```commandOut feline2 "lake exe feline test1.txt test2.txt"
It's time to find a warm spot
and curl up!
```
:::

마지막으로 {lit}`-` 인수도 올바르게 처리해야 한다.
```command feline2 "feline/2" (shell := true)
echo "and purr" | lake exe feline test1.txt - test2.txt
```

이 명령의 출력은 다음과 같아야 한다.
```commandOut feline2 "echo \"and purr\" | lake exe feline test1.txt - test2.txt"
It's time to find a warm spot
and purr
and curl up!
```


# 연습문제
%%%
tag := "example-cat-exercise"
%%%

{lit}`feline`이 사용법을 안내하도록 확장하라.
명령줄 인수 {lit}`--help`를 받으면 사용 가능한 명령줄 옵션에 관한 설명을 표준 출력에 쓰도록 하라.
