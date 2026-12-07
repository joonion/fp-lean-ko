module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.MonadTransformers.Conveniences"

#doc (Manual) "그 밖의 편의 기능" =>
%%%
file := "Additional-Conveniences"
tag := "monad-transformer-conveniences"
%%%

# 파이프 연산자
%%%
tag := "pipe-operators"
%%%

보통 함수는 인수 앞에 쓴다. 그러면 프로그램을 왼쪽에서 오른쪽으로 읽을 때 자연히 함수의 _출력_에 초점을 맞추게 된다. 함수에는 달성할 목표, 곧 계산할 값이 있고 인수는 그 목표를 달성하는 데 필요한 재료다. 하지만 어떤 프로그램은 입력을 받아 여러 단계에 걸쳐 다듬어 출력을 만든다고 생각하는 편이 이해하기 쉽다. Lean에는 이런 경우에 쓸 수 있는 _파이프라인 연산자_(pipeline operator)가 있다. F#의 연산자와 비슷하며, Clojure의 스레딩 매크로가 유용한 상황에 쓸 수 있다.

파이프라인 {anchorTerm pipelineShort}`E₁ |> E₂`는 {anchorTerm pipelineShort}`E₂ E₁`을 줄여 쓴 것이다. 예를 들어 다음 식을 평가하면
```anchor some5
#eval some 5 |> toString
```
이런 결과가 나온다.
```anchorInfo some5
"(some 5)"
```
관점을 바꾸는 것만으로도 어떤 프로그램은 읽기 쉬워지지만, 파이프라인의 진가는 여러 단계를 이을 때 드러난다.

다음과 같이 정의하고

```anchor times3
def times3 (n : Nat) : Nat := n * 3
```
아래 파이프라인을 평가하면
```anchor itIsFive
#eval 5 |> times3 |> toString |> ("It is " ++ ·)
```
이런 결과가 나온다.
```anchorInfo itIsFive
"It is 15"
```
일반적으로 파이프라인 {anchorTerm pipeline}`E₁ |> E₂ |> E₃ |> E₄`는 중첩된 함수 적용 {anchorTerm pipeline}`E₄ (E₃ (E₂ E₁))`을 줄여 쓴 것이다.

파이프라인을 반대 방향으로 쓸 수도 있다. 이때는 변환할 데이터가 맨 앞에 오지는 않지만, 겹겹이 쌓인 괄호 때문에 읽기 어려운 코드에서 함수 적용 단계를 분명하게 보여 줄 수 있다. 앞의 예는 다음과 같이 써도 동등하다.
```anchor itIsAlsoFive
#eval ("It is " ++ ·) <| toString <| times3 <| 5
```
이 식을 풀어 쓰면 다음과 같다.
```anchor itIsAlsoFiveParens
#eval ("It is " ++ ·) (toString (times3 5))
```

Lean의 메서드 점 표기법도 파이프라인과 비슷한 구실을 한다. 점 앞에 있는 식의 타입 이름을 이용해 점 뒤에 오는 연산자의 이름 공간을 찾는다. 파이프라인 연산자가 없어도 {anchorTerm listReverse}`List.reverse [1, 2, 3]` 대신 {anchorTerm listReverse}`[1, 2, 3].reverse`라고 쓸 수 있다. 다만 점 표기법으로 함수를 여럿 연결할 때도 파이프라인 연산자가 유용하다. {anchorTerm listReverseDropReverse}`([1, 2, 3].reverse.drop 1).reverse`는 {anchorTerm listReverseDropReverse}`[1, 2, 3] |> List.reverse |> List.drop 1 |> List.reverse`로 쓸 수 있다. 이 표기에서는 함수가 인수를 받는다는 이유만으로 식을 괄호로 감쌀 필요가 없다. Kotlin이나 C#처럼 메서드 호출을 잇는 편리함을 누리지만 이름 공간은 여전히 직접 적어야 한다. Lean은 여기서 한 걸음 더 나아가 ‘파이프라인 점’ 연산자도 제공한다. 이 연산자는 파이프라인처럼 함수를 묶으면서 타입 이름으로 이름 공간을 찾는다. 이를 쓰면 앞의 예는 {anchorTerm listReverseDropReversePipe}`[1, 2, 3] |>.reverse |>.drop 1 |>.reverse`가 된다.

# 무한 반복문
%%%
tag := "infinite-loops"
%%%

{kw}`do` 블록 안에서 {kw}`repeat` 키워드는 무한 반복문을 시작한다. 다음처럼 문자열 {anchorTerm spam}`"Spam!"`을 끊임없이 출력하는 프로그램을 쓸 수 있다.

```anchor spam
def spam : IO Unit := do
  repeat IO.println "Spam!"
```
{kw}`repeat` 반복문에서도 {kw}`for` 반복문처럼 {kw}`break`와 {kw}`continue`를 쓸 수 있다.

{ref "streams"}[{lit}`feline` 구현]에서 본 {anchorName dump (module := FelineLib)}`dump` 함수는 재귀 함수로 끝없이 실행한다.
```anchor dump (module := FelineLib)
partial def dump (stream : IO.FS.Stream) : IO Unit := do
  let buf ← stream.read bufsize
  if buf.isEmpty then
    pure ()
  else
    let stdout ← IO.getStdout
    stdout.write buf
    dump stream
```
{kw}`repeat`를 쓰면 이 함수를 훨씬 짧게 만들 수 있다.

```anchor dump
def dump (stream : IO.FS.Stream) : IO Unit := do
  let stdout ← IO.getStdout
  repeat do
    let buf ← stream.read bufsize
    if buf.isEmpty then break
    stdout.write buf
```

{anchorName spam}`spam`도 {anchorName dump}`dump`도 그 자체가 무한 재귀를 하지는 않으므로 {kw}`partial`로 선언할 필요가 없다. 대신 {kw}`repeat`가 사용하는 타입의 {anchorTerm names}`ForM` 인스턴스가 {kw}`partial`이다. 부분 함수라는 성질은 호출하는 함수에 ‘전염’되지 않는다.

# while 반복문
%%%
tag := "while-loops"
%%%

가변 지역 변수를 쓸 때는 {kw}`repeat` 안에서 {kw}`if`로 조건을 검사해 {kw}`break`하는 대신 {kw}`while` 반복문을 쓰면 편리하다.

```anchor dumpWhile
def dump (stream : IO.FS.Stream) : IO Unit := do
  let stdout ← IO.getStdout
  let mut buf ← stream.read bufsize
  while not buf.isEmpty do
    stdout.write buf
    buf ← stream.read bufsize
```
내부적으로 {kw}`while`은 {kw}`repeat`를 더 간단하게 적은 표기일 뿐이다.
