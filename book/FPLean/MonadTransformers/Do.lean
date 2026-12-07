module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.MonadTransformers.Do"


#doc (Manual) "do 표기법의 추가 기능" =>
%%%
file := "More-do-Features"
tag := "more-do-features"
%%%

Lean의 {kw}`do` 표기법을 쓰면 명령형 언어와 비슷한 구문으로 모나드 프로그램을 작성할 수 있다. {kw}`do` 표기법은 모나드를 편리하게 쓰는 구문 외에도 몇몇 모나드 변환기를 쓰는 구문을 제공한다.

# 분기가 하나뿐인 {kw}`if`
%%%
tag := "single-branched-if"
%%%

모나드를 쓰다 보면 어떤 조건이 참일 때만 부수 효과를 일으키고 싶을 때가 많다. 예를 들어 {anchorName countLettersModify (module := Examples.MonadTransformers.Defs)}`countLetters`에서는 문자가 모음이나 자음인지 검사하고, 둘 다 아니면 상태를 그대로 둔다. 이를 표현하려고 {kw}`else` 분기에는 아무 효과도 없는 {anchorTerm countLettersModify (module := Examples.MonadTransformers.Defs)}`pure ()`를 썼다.

```anchor countLettersModify (module := Examples.MonadTransformers.Defs)
def countLetters (str : String) : StateT LetterCounts (Except Err) Unit :=
  let rec loop (chars : List Char) := do
    match chars with
    | [] => pure ()
    | c :: cs =>
      if c.isAlpha then
        if vowels.contains c then
          modify fun st => {st with vowels := st.vowels + 1}
        else if consonants.contains c then
          modify fun st => {st with consonants := st.consonants + 1}
        else -- modified or non-English letter
          pure ()
      else throw (.notALetter c)
      loop cs
  loop str.toList
```

{kw}`if`가 식이 아니라 {kw}`do` 블록 안의 문장일 때는 {anchorTerm countLettersModify (module:=Examples.MonadTransformers.Defs)}`else pure ()`를 생략해도 Lean이 자동으로 넣어 준다. 다음 {anchorName countLettersNoElse}`countLetters` 정의는 앞의 정의와 완전히 동등하다.

```anchor countLettersNoElse
def countLetters (str : String) : StateT LetterCounts (Except Err) Unit :=
  let rec loop (chars : List Char) := do
    match chars with
    | [] => pure ()
    | c :: cs =>
      if c.isAlpha then
        if vowels.contains c then
          modify fun st => {st with vowels := st.vowels + 1}
        else if consonants.contains c then
          modify fun st => {st with consonants := st.consonants + 1}
      else throw (.notALetter c)
      loop cs
  loop str.toList
```
상태 모나드를 이용해 리스트에서 모나드 검사를 통과하는 원소 수를 세는 프로그램을 다음과 같이 쓸 수 있다.

```anchor count
def count [Monad m] [MonadState Nat m] (p : α → m Bool) : List α → m Unit
  | [] => pure ()
  | x :: xs => do
    if ← p x then
      modify (· + 1)
    count p xs
```

마찬가지로 {lit}`if not E1 then STMT...` 대신 {lit}`unless E1 do STMT...`를 쓸 수 있다. {anchorName count}`count`와 반대로 모나드 검사를 통과하지 _못하는_ 원소의 수를 세려면 {kw}`if`를 {kw}`unless`로 바꾸면 된다.

```anchor countNot
def countNot [Monad m] [MonadState Nat m] (p : α → m Bool) : List α → m Unit
  | [] => pure ()
  | x :: xs => do
    unless ← p x do
      modify (· + 1)
    countNot p xs
```

분기가 하나뿐인 {kw}`if`나 {kw}`unless`를 이해하는 데는 모나드 변환기가 필요하지 않다. 빠진 분기를 {anchorTerm count}`pure ()`로 채울 뿐이다. 하지만 이 절에서 이어서 다룰 기능을 구현할 때는 Lean이 {kw}`do` 블록을 자동으로 다시 써서, 원래 {kw}`do` 블록이 쓰인 모나드 위에 지역적으로 변환기를 하나 더한다.

# 조기 반환
%%%
tag := "early-return"
%%%

표준 라이브러리의 함수 {anchorName findHuh}`List.find?`는 리스트에서 검사를 통과하는 첫 원소를 반환한다. {anchorName findHuh}`Option`이 모나드라는 점을 이용하지 않고 간단히 구현하려면 재귀 함수로 리스트를 훑다가 원하는 원소를 찾았을 때 {kw}`if`로 반복을 끝내면 된다.

```anchor findHuhSimple
def List.find? (p : α → Bool) : List α → Option α
  | [] => none
  | x :: xs =>
    if p x then
      some x
    else
      find? p xs
```

명령형 언어에는 보통 함수 실행을 중단하고 호출자에게 값을 즉시 돌려주는 {kw}`return` 키워드가 있다. Lean의 {kw}`do` 표기법에서도 이를 쓸 수 있다. {kw}`return`은 {kw}`do` 블록의 실행을 끝내고 {kw}`return`의 인수를 모나드에서 반환할 값으로 삼는다. 따라서 {anchorName findHuhFancy}`List.find?`를 다음처럼 작성할 수도 있다.

```anchor findHuhFancy
def List.find? (p : α → Bool) : List α → Option α
  | [] => failure
  | x :: xs => do
    if p x then return x
    find? p xs
```

명령형 언어의 조기 반환은 호출 스택에서 현재 프레임 하나만 벗어날 수 있는 예외와 비슷하다. 조기 반환과 예외 모두 코드 블록의 실행을 끝내고, 사실상 주변 코드를 던져진 값으로 대체한다. Lean은 내부적으로 {anchorName runCatch}`ExceptT`의 한 버전을 써서 조기 반환을 구현한다. 조기 반환이 있는 {kw}`do` 블록마다 예외 처리기(함수 {anchorName MonadExcept (module:=Examples.MonadTransformers.Defs)}`tryCatch`에서 말하는 의미의 처리기)를 씌운다. 조기 반환은 값을 예외로 던지는 코드로 바뀌고, 처리기가 그 값을 잡아 즉시 반환한다. 즉 {kw}`do` 블록의 원래 반환 타입을 예외 타입으로도 쓴다.

구체적으로 살펴보자. 보조 함수 {anchorName runCatch}`runCatch`는 예외 타입과 반환 타입이 같을 때 모나드 변환기 스택의 맨 위에서 {anchorName runCatch}`ExceptT` 한 겹을 벗겨 낸다.

```anchor runCatch
def runCatch [Monad m] (action : ExceptT α m α) : m α := do
  match ← action with
  | Except.ok x => pure x
  | Except.error x => pure x
```
조기 반환을 쓰던 {anchorName findHuh}`List.find?`의 {kw}`do` 블록은 {anchorName desugaredFindHuh}`runCatch`으로 감싸고 조기 반환을 {anchorName desugaredFindHuh}`throw`로 바꾸면 조기 반환이 없는 {kw}`do` 블록으로 변환된다.

```anchor desugaredFindHuh
def List.find? (p : α → Bool) : List α → Option α
  | [] => failure
  | x :: xs =>
    runCatch do
      if p x then throw x else pure ()
      monadLift (find? p xs)
```

조기 반환은 인수나 입력이 잘못되면 일찍 끝내는 명령줄 프로그램에서도 유용하다. 본격적인 작업에 들어가기 전에 먼저 인수와 입력을 검증하는 프로그램이 많다. 다음 {ref "running-a-program"}[인사 프로그램 {lit}`hello-name`] 버전에서는 명령줄 인수가 하나도 없는지 확인한다.
```anchor main (module := EarlyReturn)
def main (argv : List String) : IO UInt32 := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  let stderr ← IO.getStderr

  unless argv == [] do
    stderr.putStrLn s!"Expected no arguments, but got {argv.length}"
    return 1

  stdout.putStrLn "How would you like to be addressed?"
  stdout.flush

  let name := (← stdin.getLine).trimAscii
  if name.isEmpty then
    stderr.putStrLn s!"No name provided"
    return 1

  stdout.putStrLn s!"Hello, {name}!"

  return 0
```
인수 없이 실행하고 이름으로 {lit}`David`를 입력하면 앞의 버전과 결과가 같다.
```interaction «early-return» "early-return"
{ command := "lean", args := #["--run", "EarlyReturn.lean"],
  script := #[
    .expect "How would you like to be addressed?",
    .send "David",
    .expect "Hello, David!",
    .exitCode 0] }
---
$ lean --run EarlyReturn.lean
< How would you like to be addressed?
> David
< Hello, David!
```

질문에 답하는 대신 명령줄 인수로 이름을 넘기면 오류가 난다.
```interaction «early-return» "early-return"
{ command := "lean", args := #["--run", "EarlyReturn.lean", "David"],
  script := #[
    .expect "Expected no arguments, but got 1",
    .exitCode 1] }
---
$ lean --run EarlyReturn.lean David
< Expected no arguments, but got 1
```

이름을 입력하지 않으면 다른 오류가 난다.
```interaction «early-return» "early-return"
{ command := "lean", args := #["--run", "EarlyReturn.lean"],
  script := #[
    .expect "How would you like to be addressed?",
    .send "",
    .expect "No name provided",
    .exitCode 1] }
---
$ lean --run EarlyReturn.lean
< How would you like to be addressed?
>
< No name provided
```

조기 반환을 쓰면 다음 버전처럼 제어 흐름을 여러 겹 중첩할 필요가 없다. 다음은 조기 반환을 쓰지 않은 코드다.
```anchor nestedmain (module := EarlyReturn)
def main (argv : List String) : IO UInt32 := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  let stderr ← IO.getStderr

  if argv != [] then
    stderr.putStrLn s!"Expected no arguments, but got {argv.length}"
    pure 1
  else
    stdout.putStrLn "How would you like to be addressed?"
    stdout.flush

    let name := (← stdin.getLine).trimAscii
    if name.isEmpty then
      stderr.putStrLn s!"No name provided"
      pure 1
    else
      stdout.putStrLn s!"Hello, {name}!"
      pure 0
```

Lean의 조기 반환이 명령형 언어와 다른 중요한 점은 현재 {kw}`do` 블록에만 적용된다는 것이다. 함수 정의 전체가 같은 {kw}`do` 블록 안에 있으면 이 차이는 드러나지 않는다. 하지만 다른 구문 안에 {kw}`do`가 들어 있으면 차이가 분명해진다. 예를 들어 {anchorName greet}`greet`의 정의가 다음과 같다고 하자.

```anchor greet
def greet (name : String) : String :=
  "Hello, " ++ Id.run do return name
```
식 {anchorTerm greetDavid}`greet "David"`을 평가하면 {anchorTerm greetDavid}`"David"`만 나오는 것이 아니라 {anchorTerm greetDavid}`"Hello, David"`가 나온다.

# 반복문
%%%
tag := "loops"
%%%

변경 가능한 상태를 쓰는 프로그램을 상태를 인수로 전달하는 프로그램으로 다시 쓸 수 있듯이, 어떤 반복문이든 재귀 함수로 다시 쓸 수 있다. 한 관점에서는 {anchorName findHuh}`List.find?`를 재귀 함수로 쓰는 편이 가장 분명하다. 정의가 리스트의 구조를 그대로 따르기 때문이다. 머리가 검사를 통과하면 그 값을 반환하고, 아니면 꼬리에서 찾아본다. 더 남은 원소가 없으면 답은 {anchorName findHuhSimple}`none`다. 다른 관점에서는 {anchorName findHuh}`List.find?`를 반복문으로 쓰는 편이 가장 분명하다. 프로그램은 원소를 차례로 확인하다가 조건에 맞는 원소를 찾으면 그 자리에서 끝난다. 값을 반환하지 않고 반복을 마쳤다면 답은 {anchorName findHuhSimple}`none`다.

## ForM으로 반복하기
%%%
tag := "looping-with-forM"
%%%

Lean에는 컨테이너 타입의 원소를 순회하는 방법을 나타내는 타입 클래스 {anchorName ForM}`ForM`이 있다.

```anchor ForM
class ForM (m : Type u → Type v) (γ : Type w₁)
    (α : outParam (Type w₂)) where
  forM (coll : γ) (f : α → m PUnit) : m PUnit
```
이 클래스는 상당히 일반적이다. 매개변수 {anchorName ForM}`m`은 원하는 효과를 제공하며 보통은 모나드다. {anchorName ForM}`γ`는 순회할 컬렉션의 타입이고 {anchorName ForM}`α`는 그 안에 있는 원소의 타입이다. 대개 {anchorName ForM}`m`에는 어느 모나드든 쓸 수 있지만, 가령 {anchorName printArray}`IO` 안에서만 순회할 수 있는 자료구조도 가능하다. 메서드 {anchorName ForM}`forM`은 컬렉션과 작업을 받아 각 원소에 대해 작업을 실행해 효과를 일으킨다.

{anchorName ListForM}`List`의 인스턴스에서는 {anchorName ListForM}`m`에 어느 모나드든 올 수 있고, {anchorName ForM}`γ`에는 {anchorTerm ListForM}`List α`를 쓴다. 클래스의 {anchorName ForM}`α`는 리스트 안의 원소 타입 {anchorName ListForM}`α`와 같다.

```anchor ListForM
def List.forM [Monad m] : List α → (α → m PUnit) → m PUnit
  | [], _ => pure ()
  | x :: xs, action => do
    action x
    forM xs action

instance [Monad m] : ForM m (List α) α where
  forM := List.forM
```
{ref "reader-io-implementation"}[{lit}`doug`의 {anchorName doList (module := DirTree)}`doList` 함수]는 리스트에 맞게 작성한 {anchorName ForM}`forM`이다. {anchorName ForM}`forM`을 쓰면 {anchorName countLettersForM}`countLetters`를 훨씬 짧게 작성할 수 있다.

```anchor countLettersForM
def countLetters (str : String) : StateT LetterCounts (Except Err) Unit :=
  forM str.toList fun c => do
    if c.isAlpha then
      if vowels.contains c then
        modify fun st => {st with vowels := st.vowels + 1}
      else if consonants.contains c then
        modify fun st => {st with consonants := st.consonants + 1}
    else throw (.notALetter c)
```


{anchorName ManyForM}`Many`의 인스턴스도 매우 비슷하다.

```anchor ManyForM
def Many.forM [Monad m] : Many α → (α → m PUnit) → m PUnit
  | Many.none, _ => pure ()
  | Many.more first rest, action => do
    action first
    forM (rest ()) action

instance [Monad m] : ForM m (Many α) α where
  forM := Many.forM
```

{anchorName ForM}`γ`에는 어떤 타입이든 올 수 있으므로 {anchorName ForM}`ForM`은 다형성이 없는 컬렉션도 지원한다. 아주 간단한 예로, 주어진 수보다 작은 자연수를 역순으로 담는 컬렉션을 생각해 보자.

```anchor AllLessThan
structure AllLessThan where
  num : Nat
```
이 컬렉션의 {anchorName ForM}`ForM` 연산은 주어진 수보다 작은 {anchorName ListCount}`Nat` 값 각각에 전달받은 작업을 적용한다.

```anchor AllLessThanForM
def AllLessThan.forM [Monad m]
    (coll : AllLessThan) (action : Nat → m Unit) :
    m Unit :=
  let rec countdown : Nat → m Unit
    | 0 => pure ()
    | n + 1 => do
      action n
      countdown n
  countdown coll.num

instance [Monad m] : ForM m AllLessThan Nat where
  forM := AllLessThan.forM
```
5보다 작은 각 수에 {anchorName AllLessThanForMRun}`IO.println`을 실행하려면 {anchorName ForM}`ForM`을 쓰면 된다.
```anchor AllLessThanForMRun
#eval forM { num := 5 : AllLessThan } IO.println
```
```anchorInfo AllLessThanForMRun
4
3
2
1
0
```

특정 모나드에서만 동작하는 {anchorName ForM}`ForM` 인스턴스의 예로는 표준 입력 같은 IO 스트림에서 한 줄씩 읽으며 순회하는 인스턴스가 있다.
```anchor LinesOf (module := ForMIO)
structure LinesOf where
  stream : IO.FS.Stream

partial def LinesOf.forM
    (readFrom : LinesOf) (action : String → IO Unit) :
    IO Unit := do
  let line ← readFrom.stream.getLine
  if line == "" then return ()
  action line
  forM readFrom action

instance : ForM IO LinesOf String where
  forM := LinesOf.forM
```
스트림이 유한하다는 보장이 없으므로 {anchorName LinesOf (module := ForMIO)}`LinesOf.forM`의 정의에는 {kw}`partial`을 표시한다. 여기서 {anchorName names}`IO.FS.Stream.getLine`은 {anchorName countToThree}`IO` 모나드에서만 동작하므로 다른 모나드로는 순회할 수 없다.

다음 예제 프로그램은 이 반복 구문을 이용해 글자가 하나도 없는 줄을 걸러 낸다.
```anchor main (module := ForMIO)
def main (argv : List String) : IO UInt32 := do
  if argv != [] then
    IO.eprintln "Unexpected arguments"
    return 1

  forM (LinesOf.mk (← IO.getStdin)) fun line => do
    if line.any (·.isAlpha) then
      IO.print line

  return 0
```
```commands formio "formio" (show := false)
$ ls
expected
test-data
$ cp ../ForMIO.lean .
$ ls
ForMIO.lean
expected
test-data
```
{lit}`test-data` 파일의 내용은 다음과 같다.
```file formio "formio/test-data"
Hello!
!!!!!
12345
abc123

Ok
```
이 프로그램을 {lit}`ForMIO.lean`에 저장하고 실행하면 다음 결과가 나온다.
```commands formio "formio"
$ lean --run ForMIO.lean < test-data
Hello!
abc123
Ok
```

## 반복 중단하기
%%%
tag := "break"
%%%

{anchorName ForM}`ForM`으로는 반복을 도중에 끝내기가 어렵다. {anchorName AllLessThan}`AllLessThan` 안의 {anchorName AllLessThan}`Nat` 값들을 순회하다가 {anchorTerm OptionTcountToThree}`3`에 이르면 멈추는 함수를 쓰려면 중간에 반복을 중단할 수단이 필요하다. 한 가지 방법은 {anchorName ForM}`ForM`과 모나드 변환기 {anchorName OptionTExec}`OptionT`를 함께 쓰는 것이다. 먼저 변환된 계산의 반환값과 성공 여부를 모두 버리는 {anchorName OptionTExec}`OptionT.exec`을 정의한다.

```anchor OptionTExec
def OptionT.exec [Applicative m] (action : OptionT m α) : m Unit :=
  action *> pure ()
```
그러면 {anchorName OptionTExec}`OptionT`의 {anchorName AlternativeOptionT (module:=Examples.MonadTransformers.Defs)}`Alternative` 인스턴스가 제공하는 실패 연산을 이용해 반복을 일찍 끝낼 수 있다.

```anchor OptionTcountToThree
def countToThree (n : Nat) : IO Unit :=
  let nums : AllLessThan := ⟨n⟩
  OptionT.exec (forM nums fun i => do
    if i < 3 then failure else IO.println i)
```
간단히 시험해 보면 의도한 대로 동작한다.
```anchor optionTCountSeven
#eval countToThree 7
```
```anchorInfo optionTCountSeven
6
5
4
3
```

하지만 이 코드는 읽기가 그리 쉽지 않다. 반복을 일찍 끝내는 일은 흔하므로 Lean에는 이를 더 쉽게 해 주는 구문이 있다. 같은 함수를 다음과 같이 쓸 수 있다.

```anchor countToThree
def countToThree (n : Nat) : IO Unit := do
  let nums : AllLessThan := ⟨n⟩
  for i in nums do
    if i < 3 then break
    IO.println i
```
시험해 보면 앞의 버전과 똑같이 동작한다.
```anchor countSevenFor
#eval countToThree 7
```
```anchorInfo countSevenFor
6
5
4
3
```

:::paragraph
{kw}`for`{lit}` ...`{kw}`in`{lit}` ...`{kw}`do`{lit}` ...` 구문은 {anchorName ForInIOAllLessThan}`ForIn`이라는 타입 클래스를 쓰는 코드로 바뀐다. 이 클래스는 {anchorName ForM}`ForM`보다 조금 더 복잡하며 상태와 조기 종료 여부도 추적한다. 표준 라이브러리의 {anchorName ForInIOAllLessThan}`ForM.forIn`은 {anchorName ForM}`ForM` 인스턴스를 {anchorName ForInIOAllLessThan}`ForIn` 인스턴스로 바꿔 준다. 내부적으로 {anchorName countLettersForM}`StateT`와 {anchorName runCatch}`ExceptT`를 쓰므로, {anchorName ForM}`ForM` 인스턴스는 특정 모나드 하나에서만 동작해서는 안 되고 모나드 변환기로 만든 모나드에서도 쓸 수 있어야 한다. {anchorName ForM}`ForM` 인스턴스를 바탕으로 {kw}`for` 반복문을 쓰려면 다음과 같은 정의를 추가하면 된다. {anchorName AllLessThan}`AllLessThan`과 {anchorName AllLessThan}`Nat`은 상황에 맞는 타입으로 바꾼다.
```anchor ForInIOAllLessThan
instance [Monad m] : ForIn m AllLessThan Nat where
  forIn := ForM.forIn
```
:::

{kw}`for` 반복문 안에서도 조기 반환을 쓸 수 있다. 조기 반환을 쓰는 {kw}`do` 블록을 예외 모나드 변환기로 바꾸는 방식은 {anchorName ForM}`ForM` 안에서도 그대로 동작한다. 앞에서 {anchorName OptionTExec}`OptionT`로 반복을 멈춘 것과 같은 원리다. 다음 {anchorName findHuh}`List.find?` 버전은 두 기능을 모두 쓴다.

```anchor findHuh
def List.find? (p : α → Bool) (xs : List α) : Option α := do
  for x in xs do
    if p x then return x
  failure
```

{kw}`for` 반복문에는 {kw}`break` 외에도 현재 반복에서 본문의 나머지를 건너뛰는 {kw}`continue`가 있다. 조건을 만족하지 않는 원소를 건너뛰도록 {anchorName findHuhCont}`List.find?`를 다음처럼 작성할 수도 있다. 다만 뜻을 알아보기는 더 어렵다.

```anchor findHuhCont
def List.find? (p : α → Bool) (xs : List α) : Option α := do
  for x in xs do
    if not (p x) then continue
    return x
  failure
```

{termAnchor "--tech-term-range"}[]{deftech (key := "range")}[*범위*](range)는 어떤 타입의 연속한 원소들을 하한에서 상한까지 나타낸다. 경계가 _열려_ 있으면 그 경곗값을 범위에 포함하지 않고, _닫혀_ 있으면 포함한다. 한쪽이나 양쪽에 경계를 두지 않을 수도 있다. 이 경우에는 무한히 이어지거나 타입의 최솟값 또는 최댓값에 이를 때까지 이어진다.

:::paragraph
범위는 여러 타입으로 나타내며 이름만 보면 경계의 종류를 알 수 있다. 이름은 모두 {lit}`R`로 시작하고 그다음 두 글자는 차례로 하한과 상한을 나타낸다.

* {lit}`o`는 경곗값을 포함하지 않는 열린 경계다.
* {lit}`c`는 경곗값을 포함하는 닫힌 경계다.
* {lit}`i`는 범위를 제한하지 않는 무한 경계다.

예를 들어 {anchorTerm names}`Std.Rco Nat`은 하한을 포함하고 상한을 포함하지 않는 {anchorName names}`Nat` 값들의 수열을 나타낸다. {anchorTerm names}`Std.Roi Nat`은 하한 바로 다음 값에서 시작하는 무한한 {anchorName names}`Nat` 수열을 나타낸다. 무한 경계를 쓴다고 해서 실제 범위가 항상 무한한 것은 아니다. 예를 들어 {anchorTerm names}`Std.Rio Nat`에는 하한을 지정하지 않지만 {anchorName names}`Nat` 자체에 {anchorTerm names}`0`이라는 최솟값이 있으므로 수열은 유한하다.
:::

Lean에는 양쪽 경계를 각각 지정해 범위를 만드는 전용 구문이 있다. 두 경계 사이에 점 세 개를 쓰고, 양쪽에는 구체적인 값이나 경계가 없음을 뜻하는 별표를 쓴다. 예를 들어 {anchorTerm ranges}`3`에서 {anchorTerm ranges}`10`까지의 범위는 {anchorTerm ranges}`3...10`으로 쓰며 타입은 {anchorTerm ranges}`Std.Rco Nat`이다. 기본적으로 범위는 왼쪽이 닫히고 오른쪽이 열린다. 따라서 {anchorTerm ranges}`3...10`은 {anchorTerm ranges}`3`은 포함하지만 {anchorTerm ranges}`10`은 포함하지 않는다. 기본값을 바꾸려면 하한이나 상한을 열 때 {lit}`<`를, 상한을 닫을 때 {lit}`=`를 쓴다. {anchorTerm ranges}`3<...=10`은 {anchorTerm ranges}`3`을 포함하지 않고 {anchorTerm ranges}`10`은 포함한다. {anchorTerm ranges}`3...=10`은 양 끝을 모두 포함하고 {anchorTerm ranges}`3<...10`은 둘 다 포함하지 않는다. {anchorTerm ranges}`3<...=10`의 타입은 {anchorTerm ranges}`Std.Roc Nat`이고 {anchorTerm ranges}`3<...10`의 타입은 {anchorTerm ranges}`Std.Roo Nat`이다. {anchorTerm ranges}`*...5`에는 {anchorTerm ranges}`0`, {anchorTerm ranges}`1`, {anchorTerm ranges}`2`, {anchorTerm ranges}`3`, {anchorTerm ranges}`4`가 들어 있고, {anchorTerm ranges}`3...*`에는 {anchorTerm ranges}`3` 이상인 모든 자연수가 들어 있다.

범위의 값은 항상 오름차순이다. 하한이 상한보다 크면 역순으로 진행하지 않고 값이 하나도 없는 범위가 된다. 예를 들어 {anchorTerm ranges}`10...3`은 비어 있다.

:::paragraph
알맞은 타입 클래스 인스턴스가 있으면 {kw}`for` 반복문으로 범위에서 값을 차례로 꺼낼 수 있다. 다음 프로그램은 4부터 8까지의 짝수를 출력한다.
```anchor fourToEight
def fourToEight : IO Unit := do
  for i in 2...5 do
    IO.println (i * 2)
```
실행 결과는 다음과 같다.
```anchorInfo fourToEightOut
4
6
8
```
다음 코드는 {anchorTerm showLetters}`'l'`부터 {anchorTerm showLetters}`'p'`까지의 글자를 출력한다.
```anchor showLetters
#eval do
  for letter in 'l'...='p' do
    IO.println letter
```
```anchorInfo showLetters
l
m
n
o
p
```
:::


마지막으로 {kw}`for` 반복문에서는 {kw}`in` 절을 쉼표로 구분해 여러 컬렉션을 나란히 순회할 수 있다. 어느 한 컬렉션에서라도 원소가 먼저 떨어지면 반복이 끝난다. 예를 들어 다음 선언을 실행하면

```anchor parallelLoop
def parallelLoop := do
  for x in ["currant", "gooseberry", "rowan"], y in 'a'...'e' do
    IO.println (x, y)
```
세 줄이 출력된다.
```anchor parallelLoopOut
#eval parallelLoop
```
```anchorInfo parallelLoopOut
(currant, a)
(gooseberry, b)
(rowan, c)
```

많은 자료구조가 {anchorName ForInIOAllLessThan}`ForIn` 타입 클래스를 확장한 버전을 구현한다. 이 버전은 원소가 해당 컬렉션에서 나왔다는 증거를 반복문 본문에 제공한다. 증거를 이용하려면 원소 이름 앞에 증거의 이름을 적는다. 다음 함수는 배열의 모든 원소를 인덱스와 함께 출력한다. 증거 {anchorName printArray}`h` 덕분에 컴파일러는 배열 조회가 모두 안전하다고 판단할 수 있다.

```anchor printArray
def printArray [ToString α] (xs : Array α) : IO Unit := do
  for h : i in 0...xs.size do
    IO.println s!"{i}:\t{xs[i]}"
```
이 예에서 {anchorName printArray}`h`는 {anchorTerm printArrayEv}`i ∈ 0...xs.size`라는 증거다. {anchorTerm printArrayEv}`xs[i]`가 안전한지 확인하는 택틱은 이를 {anchorTerm printArrayEv}`i < xs.size`의 증거로 바꿀 수 있다.

# 가변 변수
%%%
tag := "let-mut"
%%%

Lean은 조기 {kw}`return`, {kw}`else`가 없는 {kw}`if`, {kw}`for` 반복문뿐 아니라 {kw}`do` 블록 안의 가변 지역 변수도 지원한다. 내부적으로는 실제 가변 변수를 사용하는 대신 {anchorName twoStateT}`StateT`를 쓴 것과 동등한 코드로 바꾼다. 여기서도 함수형 프로그래밍으로 명령형 프로그래밍을 흉내 낸다.

가변 지역 변수를 도입하려면 보통의 {kw}`let` 대신 {kw}`let mut`를 쓴다. 다음 {anchorName two}`two`는 효과를 추가하지 않고 {kw}`do` 구문을 쓸 수 있도록 항등 모나드 {anchorName sameBlock}`Id`를 사용해 {anchorTerm two_spec}`2`까지 센다.

```anchor two
def two : Nat := Id.run do
  let mut x := 0
  x := x + 1
  x := x + 1
  return x
```
이 코드는 {anchorName twoStateT}`StateT`로 {anchorTerm twoStateT}`1`을 두 번 더하는 다음 정의와 동등하다.

```anchor twoStateT
def two : Nat :=
  let block : StateT Nat Id Nat := do
    modify (· + 1)
    modify (· + 1)
    return (← get)
  let (result, _finalState) := block 0
  result
```

가변 지역 변수는 모나드 변환기를 편리하게 쓰도록 마련된 {kw}`do` 표기법의 다른 기능과도 잘 어울린다. 다음 {anchorName three}`three`는 원소가 세 개인 리스트의 원소 수를 센다.

```anchor three
def three : Nat := Id.run do
  let mut x := 0
  for _ in [1, 2, 3] do
    x := x + 1
  return x
```
마찬가지로 {anchorName six}`six`는 리스트의 원소를 더한다.

```anchor six
def six : Nat := Id.run do
  let mut x := 0
  for y in [1, 2, 3] do
    x := x + y
  return x
```

{anchorName ListCount}`List.count`는 리스트에서 주어진 검사를 통과하는 원소의 수를 센다.

```anchor ListCount
def List.count (p : α → Bool) (xs : List α) : Nat := Id.run do
  let mut found := 0
  for x in xs do
    if p x then found := found + 1
  return found
```

지역적으로 {anchorName twoStateT}`StateT`를 명시해 쓰는 것보다 가변 지역 변수를 쓰는 편이 편리하고 읽기도 쉬울 수 있다. 하지만 명령형 언어의 가변 변수처럼 아무 제약 없이 쓸 수는 없다. 특히 가변 지역 변수는 이를 도입한 {kw}`do` 블록에서만 수정할 수 있다. 그래서 가령 {kw}`for` 반복문을 나머지 동작이 같은 재귀 보조 함수로 바꿀 수 없는 경우가 있다. 다음과 같이 {anchorName nonLocalMut}`List.count`를 작성하면
```anchor nonLocalMut
def List.count (p : α → Bool) (xs : List α) : Nat := Id.run do
  let mut found := 0
  let rec go : List α → Id Unit
    | [] => pure ()
    | y :: ys => do
      if p y then found := found + 1
      go ys
  return found
```
{anchorName nonLocalMut}`found`를 수정하려는 자리에서 오류가 난다.
```anchorError nonLocalMut
Variable `found` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `found`, consider using `let found` instead
```
재귀 함수는 항등 모나드에서 작성했지만 {anchorName twoStateT}`StateT`로 변환되는 모나드는 변수를 도입한 {kw}`do` 블록의 모나드뿐이기 때문이다.

# 어디까지가 같은 {kw}`do` 블록일까?
%%%
tag := "do-block-boundaries"
%%%

{kw}`do` 표기법의 여러 기능은 하나의 {kw}`do` 블록에만 적용된다. 조기 반환은 현재 블록을 끝내고 가변 변수는 정의된 블록 안에서만 수정할 수 있다. 이런 기능을 제대로 쓰려면 어디까지가 ‘같은 블록’인지 알아야 한다.

일반적으로 {kw}`do` 키워드 뒤에 들여쓴 부분이 한 블록이고, 그 바로 아래에 나열한 문장이 블록에 속한다. 그 안에 별도의 독립된 블록이 있다면, 그 안쪽 블록의 문장까지 바깥 블록에 속하지는 않는다. 다만 같은 블록으로 보는 기준에는 미묘한 점이 있으므로 예를 들어 보자. 가변 변수가 있는 프로그램을 작성해 어느 자리에서 변수를 바꿀 수 있는지 시험해 보면 정확한 규칙을 확인할 수 있다. 다음 프로그램에서 변수의 갱신은 분명히 변수 정의와 같은 블록에 있다.

```anchor sameBlock
example : Id Unit := do
  let mut x := 0
  x := x + 1
```

{lit}`:=`로 이름을 정의하는 {kw}`let` 문 안의 {kw}`do` 블록에서 값을 바꾸려 하면, 그 자리는 바깥 블록에 속하지 않는다.
```anchor letBodyNotBlock
example : Id Unit := do
  let mut x := 0
  let other := do
    x := x + 1
  other
```
```anchorError letBodyNotBlock
Variable `x` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `x`, consider using `let x` instead
```
반면 {lit}`←`로 이름을 정의하는 {kw}`let` 문 아래에 있는 {kw}`do` 블록은 바깥 블록의 일부로 간주한다. 따라서 Lean은 다음 프로그램을 받아들인다.

```anchor letBodyArrBlock
example : Id Unit := do
  let mut x := 0
  let other ← do
    x := x + 1
  pure other
```

함수의 인수로 넘긴 {kw}`do` 블록도 바깥 블록과 독립적이다. Lean은 다음 프로그램을 받아들이지 않는다.
```anchor funArgNotBlock
example : Id Unit := do
  let mut x := 0
  let addFour (y : Id Nat) := Id.run y + 4
  addFour do
    x := 5
```
```anchorError funArgNotBlock
Variable `x` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `x`, consider using `let x` instead
```

{kw}`do` 키워드가 완전히 중복되는 자리에서는 새 블록이 생기지 않는다. 다음 프로그램은 Lean이 받아들이며, 이 절의 첫 번째 프로그램과 동등하다.

```anchor collapsedBlock
example : Id Unit := do
  let mut x := 0
  do x := x + 1
```

{kw}`do` 아래의 분기, 예컨대 {kw}`match`나 {kw}`if`가 도입한 분기의 본문은 바깥 블록에 속한다. 중복되는 {kw}`do`를 덧붙여도 마찬가지다. Lean은 다음 프로그램을 모두 받아들인다.

```anchor ifDoSame
example : Id Unit := do
  let mut x := 0
  if x > 2 then
    x := x + 1
```

```anchor ifDoDoSame
example : Id Unit := do
  let mut x := 0
  if x > 2 then do
    x := x + 1
```

```anchor matchDoSame
example : Id Unit := do
  let mut x := 0
  match true with
  | true => x := x + 1
  | false => x := 17
```

```anchor matchDoDoSame
example : Id Unit := do
  let mut x := 0
  match true with
  | true => do
    x := x + 1
  | false => do
    x := 17
```
마찬가지로 {kw}`for`나 {kw}`unless` 구문에 나오는 {kw}`do`는 구문의 일부일 뿐 새 {kw}`do` 블록을 열지 않는다. 따라서 다음 프로그램도 모두 허용된다.

```anchor doForSame
example : Id Unit := do
  let mut x := 0
  for y in 1...5 do
   x := x + y
```

```anchor doUnlessSame
example : Id Unit := do
  let mut x := 0
  unless 1 < 5 do
    x := x + 1
```


# 명령형 프로그래밍일까, 함수형 프로그래밍일까?
%%%
tag := "Functional-Programming-in-Lean--Monad-Transformers--More-do-Features--Imperative-or-Functional-Programming___"
%%%

Lean의 {kw}`do` 표기법이 제공하는 명령형 기능 덕분에 많은 프로그램을 Rust, Java, C# 등에서 작성한 코드와 무척 비슷하게 쓸 수 있다. 명령형 알고리즘을 Lean으로 옮길 때 편리하고, 애초에 명령형으로 생각하는 편이 가장 자연스러운 문제도 있다. 모나드와 모나드 변환기를 도입하면 순수 함수형 언어에서도 명령형 프로그램을 작성할 수 있다. 여기에 모나드를 위한 전용 구문인 {kw}`do` 표기법이 더해지고 필요한 곳에서는 모나드를 지역적으로 변환하기도 한다. 이렇게 하면 불변성 덕분에 프로그램에 대해 엄밀하게 추론하고 타입 시스템으로 허용할 효과를 세밀하게 제어할 수 있다. 동시에 익숙한 구문과 라이브러리로 효과가 있는 프로그램도 읽기 쉽게 쓸 수 있다. 모나드와 모나드 변환기 덕분에 같은 프로그램을 함수형과 명령형이라는 두 관점에서 바라볼 수 있다.


# 연습문제
%%%
tag := "monad-transformer-do-exercises"
%%%

 * {anchorName doList (module:=DirTree)}`doList` 함수 대신 {kw}`for` 반복문을 쓰도록 {lit}`doug`를 다시 작성하라.
 * 이 절에서 배운 기능으로 코드를 더 개선할 곳이 있는가? 있다면 그 기능을 적용하라.
