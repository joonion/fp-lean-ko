module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "DirTree"

#doc (Manual) "IO와 리더 결합하기" =>
%%%
file := "Combining-IO-and-Reader"
tag := "io-reader"
%%%

리더 모나드는 응용 프로그램의 ‘현재 설정’을 여러 단계의 재귀 호출에 전달해야 할 때 유용하다. 예를 들어 {lit}`tree`는 현재 디렉터리와 그 아래의 디렉터리를 재귀적으로 훑어 파일 이름을 출력하면서, 디렉터리의 트리 구조를 문자로 그려 준다. 이 장에서 만들 {lit}`tree` 프로그램의 이름은 북미 서해안을 장식하는 웅장한 더글러스전나무에서 따온 {lit}`doug`다. 디렉터리 구조를 표시할 때 유니코드 선 문자와 그에 대응하는 ASCII 문자 중 하나를 선택할 수 있다.


예를 들어 다음 명령은 {lit}`doug-demo`라는 디렉터리 안에 여러 디렉터리와 빈 파일을 만든다.
```commands doug "doug-demo"
$$ cd doug-demo
$ mkdir -p a/b/c
$ mkdir -p a/d
$ mkdir -p a/e/f
$ touch a/b/hello
$ touch a/d/another-file
$ touch a/e/still-another-file-again
```
{lit}`doug`를 실행하면 다음과 같이 출력된다.
```commands doug "doug-demo"
$ doug
├── doug-demo/
│   ├── a/
│   │   ├── b/
│   │   │   ├── c/
│   │   │   ├── hello
│   │   ├── d/
│   │   │   ├── another-file
│   │   ├── e/
│   │   │   ├── f/
│   │   │   ├── still-another-file-again
```

# 구현
%%%
tag := "reader-io-implementation"
%%%

{lit}`doug`는 디렉터리 구조를 재귀적으로 순회하면서 하위 디렉터리로 내려갈 때 설정값을 전달한다. 설정에는 두 필드가 있다. {anchorName Config}`useASCII`는 트리 구조를 유니코드 선 문자로 표시할지, ASCII 세로줄과 붙임표로 표시할지 정한다. {anchorName Config}`currentPrefix`에는 출력의 각 줄 앞에 붙일 문자열이 들어 있다. 더 깊은 디렉터리로 들어갈수록 이 접두 문자열에는 디렉터리 안에 있다는 표시가 쌓인다. 설정을 구조체로 정의해 보자.

```anchor Config
structure Config where
  useASCII : Bool := false
  currentPrefix : String := ""
```
두 필드에는 모두 기본값이 있다. 기본 {anchorName Config}`Config`는 유니코드를 사용하며 접두 문자열은 비어 있다.

:::paragraph
사용자가 {lit}`doug`를 호출할 때 명령줄 인수를 넘길 수 있어야 한다. 사용법은 다음과 같다.

```anchor usage
def usage : String :=
  "Usage: doug [--ascii]
Options:
\t--ascii\tUse ASCII characters to display the directory structure"
```
이 사용법에 맞춰 명령줄 인수 리스트를 살펴보고 설정값을 만들 수 있다.

```anchor configFromArgs
def configFromArgs : List String → Option Config
  | [] => some {} -- both fields default
  | ["--ascii"] => some {useASCII := true}
  | _ => none
```
:::

{anchorName OldMain}`main` 함수는 설정에 따라 디렉터리 내용을 보여 주는 내부 함수 {anchorName OldMain}`dirTree`를 감싼다. {anchorName OldMain}`main`은 {anchorName OldMain}`dirTree`를 호출하기 전에 명령줄 인수를 처리한다. 또 운영체제에 알맞은 종료 코드를 반환해야 한다.

```anchor OldMain
def main (args : List String) : IO UInt32 := do
  match configFromArgs args with
  | some config =>
    dirTree config (← IO.currentDir)
    pure 0
  | none =>
    IO.eprintln s!"Didn't understand argument(s) {" ".separate args}\n"
    IO.eprintln usage
    pure 1
```
{anchorName OldMain}`IO.eprintln`은 {anchorName OldShowFile}`IO.println`과 같은 일을 하되 표준 오류로 출력한다.

디렉터리 트리에 모든 경로를 표시할 필요는 없다. 특히 이름이 {lit}`.`이나 {lit}`..`인 항목은 파일 자체를 나타낸다기보다 디렉터리를 이동할 때 쓰는 장치이므로 건너뛴다. 표시할 항목은 일반 파일과 디렉터리 두 종류다.

```anchor Entry
inductive Entry where
  | file : String → Entry
  | dir : String → Entry
```
{lit}`doug`는 파일을 표시할지, 표시한다면 어떤 종류의 항목인지를 {anchorName toEntry}`toEntry`로 결정한다.

```anchor toEntry
def toEntry (path : System.FilePath) : IO (Option Entry) := do
  match path.components.getLast? with
  | none => pure (some (.dir ""))
  | some "." | some ".." => pure none
  | some name =>
    pure (some (if (← path.isDir) then .dir name else .file name))
```
{anchorName names}`System.FilePath.components`는 디렉터리 구분자를 기준으로 경로를 나누어 구성 요소의 리스트로 바꾼다. 마지막 구성 요소가 없으면 루트 디렉터리다. 마지막 구성 요소가 이동을 위한 특수 항목({lit}`.` 또는 {lit}`..`)이면 출력에서 제외한다. 그 밖의 디렉터리나 파일은 각각의 생성자로 감싼다.

Lean의 논리 체계로는 디렉터리 트리가 유한한지 알 수 없다. 실제로 순환하는 디렉터리 구조를 만들 수 있는 시스템도 있다. 따라서 {anchorName OldDirTree}`dirTree`를 {kw}`partial`로 선언한다.

```anchor OldDirTree
partial def dirTree (cfg : Config) (path : System.FilePath) : IO Unit := do
  match ← toEntry path with
  | none => pure ()
  | some (.file name) => showFileName cfg name
  | some (.dir name) =>
    showDirName cfg name
    let contents ← path.readDir
    let newConfig := cfg.inDirectory
    doList (contents.qsort dirLT).toList fun d =>
      dirTree newConfig d.path
```
{anchorName OldDirTree}`toEntry` 호출은 {ref "nested-actions"}[중첩 작업]이다. {kw}`match`처럼 화살표를 다른 뜻으로 해석할 여지가 없는 자리에서는 괄호를 생략해도 된다. 파일 이름이 트리에 표시할 항목에 해당하지 않으면(예를 들어 {lit}`..`이면) {anchorName OldDirTree}`dirTree`는 아무 일도 하지 않는다. 일반 파일이면 {anchorName OldDirTree}`dirTree`는 보조 함수를 호출해 현재 설정대로 파일을 표시한다. 디렉터리이면 보조 함수로 이름을 표시한 뒤, 새 디렉터리에 들어왔다는 표시를 접두 문자열에 더한 설정으로 내용을 재귀적으로 표시한다. 디렉터리 내용은 출력 순서가 일정하도록 {anchorName compareEntries'}`dirLT`로 비교해 정렬한다.
```anchor compareEntries'
def dirLT (e1 : IO.FS.DirEntry) (e2 : IO.FS.DirEntry) : Bool :=
  e1.fileName < e2.fileName
```

파일과 디렉터리 이름은 {anchorName OldShowFile}`showFileName`과 {anchorName OldShowFile}`showDirName`으로 표시한다.

```anchor OldShowFile
def showFileName (cfg : Config) (file : String) : IO Unit := do
  IO.println (cfg.fileName file)

def showDirName (cfg : Config) (dir : String) : IO Unit := do
  IO.println (cfg.dirName dir)
```
두 보조 함수는 모두 {anchorName filenames}`Config`에 정의된 함수에 일을 맡긴다. 이 함수들이 ASCII와 유니코드 중 어느 쪽을 쓸지 고려한다.

```anchor filenames
def Config.preFile (cfg : Config) :=
  if cfg.useASCII then "|--" else "├──"

def Config.preDir (cfg : Config) :=
  if cfg.useASCII then "|  " else "│  "

def Config.fileName (cfg : Config) (file : String) : String :=
  s!"{cfg.currentPrefix}{cfg.preFile} {file}"

def Config.dirName (cfg : Config) (dir : String) : String :=
  s!"{cfg.currentPrefix}{cfg.preFile} {dir}/"
```
마찬가지로 {anchorName inDirectory}`Config.inDirectory`는 접두 문자열에 디렉터리 표시를 덧붙인다.

```anchor inDirectory
def Config.inDirectory (cfg : Config) : Config :=
  {cfg with currentPrefix := cfg.preDir ++ " " ++ cfg.currentPrefix}
```

디렉터리 내용의 각 항목에 IO 작업을 실행할 때는 {anchorName doList}`doList`를 쓴다. {anchorName doList}`doList`는 리스트에 있는 작업을 모두 실행하며 각 작업의 반환값에 따라 실행 경로를 바꾸지 않는다. 따라서 {anchorName ConfigIO}`Monad`의 표현력까지는 필요 없고 어느 {anchorName doList}`Applicative`에서나 동작한다.

```anchor doList
def doList [Applicative f] : List α → (α → f Unit) → f Unit
  | [], _ => pure ()
  | x :: xs, action =>
    action x *>
    doList xs action
```


# 사용자 정의 모나드 사용하기
%%%
tag := "reader-io-custom-monad"
%%%

이렇게 구현한 {lit}`doug`는 잘 동작하지만 설정을 일일이 넘기는 것은 번거롭고 실수하기도 쉽다. 예를 들어 하위 디렉터리에 잘못된 설정을 넘겨도 타입 검사에서는 잡히지 않는다. 리더 효과를 쓰면 명시적으로 바꾸지 않는 한 모든 재귀 호출에 같은 설정이 전달되고 코드도 간결해진다.

{anchorName ConfigIO}`Config`를 읽는 기능도 있는 {anchorName ConfigIO}`IO`를 만들려면 먼저 {ref "custom-environments"}[평가기 예제]에서 쓴 방법대로 타입과 그 {anchorName ConfigIO}`Monad` 인스턴스를 정의한다.

```anchor ConfigIO
def ConfigIO (α : Type) : Type :=
  Config → IO α

instance : Monad ConfigIO where
  pure x := fun _ => pure x
  bind result next := fun cfg => do
    let v ← result cfg
    next v cfg
```
이 {anchorName ConfigIO}`Monad` 인스턴스가 {anchorName Reader (module := Examples.Monads.Class)}`Reader`의 인스턴스와 다른 점은 {anchorName ConfigIO}`result`이 반환한 값에 {anchorName ConfigIO}`next`를 바로 적용하지 않는다는 것이다. 대신 {anchorName ConfigIO}`bind`가 반환하는 함수의 본문을 {anchorName ConfigIO}`IO` 모나드의 {kw}`do` 표기법으로 쓴다. {anchorName ConfigIO}`result`가 일으키는 {anchorName ConfigIO}`IO` 효과는 모두 {anchorName ConfigIO}`next`를 호출하기 전에 일어나야 한다. {anchorName ConfigIO}`IO` 모나드의 {anchorName ConfigIO}`bind` 연산자가 이 순서를 보장한다. 바탕이 되는 {anchorName ConfigIO}`IO` 타입에 유니버스 다형성이 없으므로 {anchorName ConfigIO}`ConfigIO`에도 없다.

{anchorName ConfigIO}`ConfigIO` 작업을 실행하려면 설정을 주어 {anchorName ConfigIO}`IO` 작업으로 바꾼다.

```anchor ConfigIORun
def ConfigIO.run (action : ConfigIO α) (cfg : Config) : IO α :=
  action cfg
```
호출하는 쪽에서 설정을 직접 넘겨도 되므로 이 함수가 꼭 필요한 것은 아니다. 다만 연산에 이름을 붙여 두면 코드의 어느 부분이 어느 모나드에서 실행되어야 하는지 알아보기 쉽다.

다음으로 {anchorName ConfigIO}`ConfigIO` 작업 안에서 현재 설정을 읽을 방법을 정의한다.

```anchor currentConfig
def currentConfig : ConfigIO Config :=
  fun cfg => pure cfg
```
{ref "custom-environments"}[평가기 예제]의 {anchorName Reader (module := Examples.Monads.Class)}`read`와 거의 같다. 다만 값을 바로 반환하는 대신 {anchorName ConfigIO}`IO`의 {anchorName ConfigIO}`pure`를 쓴다. 새 디렉터리에 들어가면 해당 재귀 호출 동안 현재 설정이 바뀌어야 하므로 설정을 잠시 바꿔 쓸 방법도 필요하다.

```anchor locally
def locally (change : Config → Config) (action : ConfigIO α) : ConfigIO α :=
  fun cfg => action (change cfg)
```

{lit}`doug`의 코드 중에는 설정이 필요 없는 부분이 많다. {lit}`doug`가 호출하는 Lean 표준 라이브러리의 일반 {anchorName ConfigIO}`IO` 작업도 당연히 {anchorName ConfigIO}`Config`를 요구하지 않는다. 일반 {anchorName ConfigIO}`IO` 작업은 설정 인수를 무시하는 {anchorName runIO}`runIO`로 실행할 수 있다.

```anchor runIO
def runIO (action : IO α) : ConfigIO α :=
  fun _ => action
```

이제 {anchorName MedShowFileDir}`showFileName`과 {anchorName MedShowFileDir}`showDirName`을 고쳐 {anchorName ConfigIO}`ConfigIO` 모나드에서 설정을 암시적으로 전달받게 할 수 있다. {ref "nested-actions"}[중첩 작업]으로 설정을 가져오고 {anchorName runIO}`runIO`로 실제 {anchorName MedShowFileDir}`IO.println` 호출을 실행한다.

```anchor MedShowFileDir
def showFileName (file : String) : ConfigIO Unit := do
  runIO (IO.println ((← currentConfig).fileName file))

def showDirName (dir : String) : ConfigIO Unit := do
  runIO (IO.println ((← currentConfig).dirName dir))
```

새 {anchorName MedDirTree}`dirTree`에서는 {anchorName MedDirTree}`toEntry`와 {anchorName MedDirTree}`readDir` 호출을 {anchorName runIO}`runIO`로 감싼다. 또 새 설정을 만든 뒤 프로그래머가 재귀 호출마다 어느 설정을 넘길지 기억할 필요가 없다. {anchorName MedDirTree}`locally`로 바뀐 설정의 범위를 프로그램의 작은 부분으로 한정하면 그 안에서는 그 설정만 _유효하다_.

```anchor MedDirTree
partial def dirTree (path : System.FilePath) : ConfigIO Unit := do
  match ← runIO (toEntry path) with
    | none => pure ()
    | some (.file name) => showFileName name
    | some (.dir name) =>
      showDirName name
      let contents ← runIO path.readDir
      locally (·.inDirectory)
        (doList (contents.qsort dirLT).toList fun d =>
          dirTree d.path)
```

새 {anchorName MedMain}`main`은 {anchorName ConfigIORun}`ConfigIO.run`으로 초기 설정을 넘겨 {anchorName MedMain}`dirTree`를 실행한다.

```anchor MedMain
def main (args : List String) : IO UInt32 := do
    match configFromArgs args with
    | some config =>
      (dirTree (← IO.currentDir)).run config
      pure 0
    | none =>
      IO.eprintln s!"Didn't understand argument(s) {" ".separate args}\n"
      IO.eprintln usage
      pure 1
```

이 사용자 정의 모나드를 쓰면 설정을 직접 전달할 때와 비교해 몇 가지 이점이 있다.

 1. 의도적으로 바꾸는 경우를 제외하면 설정을 그대로 전달한다는 점을 보장하기 쉽다.
 2. 설정을 전달하는 코드와 디렉터리 내용을 출력하는 코드가 더 뚜렷이 나뉜다.
 3. 프로그램이 커지면 설정을 다음 단계로 넘기기만 하는 중간 단계도 늘어난다. 설정 처리 방식이 바뀌어도 이런 단계까지 다시 작성할 필요가 없다.

반면 뚜렷한 단점도 있다.

 1. 프로그램이 발전해 모나드에 새 기능이 필요해질 때마다 {anchorName locally}`locally`와 {anchorName currentConfig}`currentConfig` 같은 기본 연산을 하나씩 고쳐야 한다.
 2. 일반 {anchorName ConfigIO}`IO` 작업을 일일이 {anchorName runIO}`runIO`로 감싸면 코드가 번잡해 프로그램의 흐름이 잘 보이지 않는다.
 3. 모나드 인스턴스를 직접 작성하면 같은 코드를 되풀이하게 된다. 다른 모나드에 리더 효과를 더하는 방식이 하나의 설계 패턴이므로 이를 문서화하고 다른 사람에게 설명하는 수고도 든다.

_모나드 변환기_를 쓰면 이 단점들을 모두 해결할 수 있다. 모나드 변환기는 모나드를 인수로 받아 새 모나드를 반환한다. 모나드 변환기의 구성 요소는 다음과 같다.
 1. 변환기 자체의 정의. 보통 타입을 받아 타입을 반환하는 함수다.
 2. 안쪽 타입이 이미 모나드라고 가정하는 {anchorName ConfigIO}`Monad` 인스턴스
 3. {anchorName runIO}`runIO`처럼 안쪽 모나드의 작업을 변환된 모나드의 작업으로 ‘올리는’ 연산자

# 임의의 모나드에 리더 추가하기
%%%
tag := "ReaderT"
%%%

{anchorName ConfigIO}`ConfigIO`에서는 {anchorTerm ConfigIO}`IO α`를 함수 타입으로 감싸서 {anchorName ConfigIO}`IO`에 리더 효과를 더했다. Lean 표준 라이브러리에는 _어떤_ 다형 타입에도 같은 일을 할 수 있는 {anchorName MyReaderT}`ReaderT`라는 함수가 있다.

```anchor MyReaderT
def ReaderT (ρ : Type u) (m : Type u → Type v) (α : Type u) :
    Type (max u v) :=
  ρ → m α
```
인수는 다음과 같다.
 * {anchorName MyReaderT}`ρ`는 리더가 읽을 수 있는 환경의 타입이다.
 * {anchorName MyReaderT}`m`은 {anchorName ConfigIO}`IO`처럼 변환할 모나드다.
 * {anchorName MyReaderT}`α`는 모나드 계산이 반환하는 값의 타입이다.
모나드 안에서 환경을 가져오는 연산자의 타입이 {anchorTerm MyReaderTread}`m ρ`이므로 {anchorName MyReaderT}`α`와 {anchorName MyReaderT}`ρ`는 같은 유니버스에 속한다.

:::paragraph
{anchorName MyReaderT}`ReaderT`를 쓰면 {anchorName ConfigIO}`ConfigIO`를 다음처럼 정의할 수 있다.

```anchor ReaderTConfigIO
abbrev ConfigIO (α : Type) : Type := ReaderT Config IO α
```
{kw}`abbrev`로 정의한 이유는 표준 라이브러리가 {anchorName ReaderTConfigIO}`ReaderT`에 제공하는 유용한 기능들이 축약할 수 없는 정의 뒤에 가려지기 때문이다. {anchorName ConfigIO}`ConfigIO`에서도 이 기능들을 쓸 수 있게 하나씩 구현하는 것보다 {anchorName ReaderTConfigIO}`ConfigIO`가 {anchorTerm ReaderTConfigIO}`ReaderT Config IO`와 똑같이 동작하게 하는 편이 쉽다.
:::

:::paragraph
직접 작성했던 {anchorName currentConfig}`currentConfig`는 리더에서 환경을 꺼내는 함수였다. 이 효과를 {anchorName MyReaderTread}`ReaderT`를 쓰는 모든 경우에 맞게 일반화해서 {anchorName MonadReader}`read`라는 이름으로 정의할 수 있다.

```anchor MyReaderTread
def read [Monad m] : ReaderT ρ m ρ :=
   fun env => pure env
```
하지만 리더 효과를 제공하는 모나드를 모두 {anchorName MyReaderT}`ReaderT`로 만드는 것은 아니다. {anchorName MonadReader}`MonadReader` 타입 클래스를 쓰면 어느 모나드라도 {anchorName MonadReader}`read` 연산자를 제공할 수 있다.

```anchor MonadReader
class MonadReader (ρ : outParam (Type u)) (m : Type u → Type v) :
    Type (max (u + 1) v) where
  read : m ρ

instance [Monad m] : MonadReader ρ (ReaderT ρ m) where
  read := fun env => pure env

export MonadReader (read)
```
환경의 타입 {anchorName MonadReader}`ρ`는 출력 매개변수다. 보통 한 모나드의 리더는 한 가지 타입의 환경만 제공하므로 모나드를 알 때 그 타입도 자동으로 결정하면 프로그램을 작성하기 편리하다.
:::

{anchorName MyReaderT}`ReaderT`의 {anchorName ConfigIO}`Monad` 인스턴스는 {anchorName ConfigIO}`ConfigIO`의 {anchorName ConfigIO}`Monad` 인스턴스와 본질적으로 같다. {anchorName ConfigIO}`IO` 자리에 임의의 모나드를 나타내는 인수 {anchorName MonadMyReaderT}`m`가 들어간다는 점만 다르다.

```anchor MonadMyReaderT
instance [Monad m] : Monad (ReaderT ρ m) where
  pure x := fun _ => pure x
  bind result next := fun env => do
    let v ← result env
    next v env
```


다음 단계는 {anchorName runIO}`runIO`를 쓰던 부분을 없애는 것이다. Lean은 모나드 타입이 일치하지 않으면 {anchorName MyMonadLift}`MonadLift`라는 타입 클래스로 실제 모나드를 기대하는 모나드로 자동 변환하려고 시도한다. 강제 변환과 비슷한 과정이다. {anchorName MyMonadLift}`MonadLift`의 정의는 다음과 같다.

```anchor MyMonadLift
class MonadLift (m : Type u → Type v) (n : Type u → Type w) where
  monadLift : {α : Type u} → m α → n α
```
{anchorName MyMonadLift}`monadLift` 메서드는 {anchorName MyMonadLift}`m` 모나드의 작업을 {anchorName MyMonadLift}`n` 모나드의 작업으로 바꾼다. 안쪽 모나드의 작업을 바깥 모나드로 올린다는 뜻에서 이 과정을 *리프팅*(lifting)이라고 한다. 이 예에서는 {anchorName ConfigIO}`IO`에서 {anchorTerm ReaderTConfigIO}`ReaderT Config IO`로 올리는 데 쓰지만 이 인스턴스는 안쪽에 _어떤_ 모나드 {anchorName MonadLiftReaderT}`m`가 있어도 동작한다.

```anchor MonadLiftReaderT
instance : MonadLift m (ReaderT ρ m) where
  monadLift action := fun _ => action
```
{anchorName MonadLiftReaderT}`monadLift`의 구현은 {anchorName runIO}`runIO`과 매우 비슷하다. 이것만으로도 {anchorName runIO}`runIO`를 쓰지 않고 {anchorName showFileAndDir}`showFileName`과 {anchorName showFileAndDir}`showDirName`을 정의하기에 충분하다.

```anchor showFileAndDir
def showFileName (file : String) : ConfigIO Unit := do
  IO.println s!"{(← read).currentPrefix} {file}"

def showDirName (dir : String) : ConfigIO Unit := do
  IO.println s!"{(← read).currentPrefix} {dir}/"
```

기존 {anchorName ConfigIO}`ConfigIO`에서 {anchorName MyReaderT}`ReaderT`를 쓰는 형태로 바꿔야 할 연산이 하나 더 있다. 바로 {anchorName locally}`locally`다. 그 정의를 {anchorName MyReaderT}`ReaderT`에 맞게 그대로 바꿀 수도 있지만 Lean 표준 라이브러리는 더 일반적인 버전을 제공한다. 표준 버전의 이름은 {anchorName MyMonadWithReader}`withReader`이고 {anchorName MyMonadWithReader}`MonadWithReader`라는 타입 클래스에 속한다.

```anchor MyMonadWithReader
class MonadWithReader (ρ : outParam (Type u)) (m : Type u → Type v) where
  withReader {α : Type u} : (ρ → ρ) → m α → m α
```
{anchorName MonadReader}`MonadReader`에서처럼 환경 {anchorName MyMonadWithReader}`ρ`는 {anchorName MyMonadWithReader}`outParam`이다. {anchorName exportWithReader}`withReader` 연산은 클래스 이름을 앞에 붙이지 않고도 쓸 수 있도록 내보낸다.

```anchor exportWithReader
export MonadWithReader (withReader)
```
{anchorName ReaderTWithReader}`ReaderT`의 인스턴스는 {anchorName locally}`locally`의 정의와 본질적으로 같다.

```anchor ReaderTWithReader
instance : MonadWithReader ρ (ReaderT ρ m) where
  withReader change action :=
    fun cfg => action (change cfg)
```

이 정의들을 갖추면 새 {anchorName readerTDirTree}`dirTree`를 작성할 수 있다.

```anchor readerTDirTree
partial def dirTree (path : System.FilePath) : ConfigIO Unit := do
  match ← toEntry path with
    | none => pure ()
    | some (.file name) => showFileName name
    | some (.dir name) =>
      showDirName name
      let contents ← path.readDir
      withReader (·.inDirectory)
        (doList (contents.qsort dirLT).toList fun d =>
          dirTree d.path)
```
{anchorName locally}`locally`를 {anchorName readerTDirTree}`withReader`로 바꾼 것 외에는 앞의 코드와 같다.


이 절에서는 직접 정의한 {anchorName ConfigIO}`ConfigIO` 타입을 {anchorName MonadMyReaderT}`ReaderT`로 바꾸어도 코드 줄 수가 크게 줄지는 않았다. 하지만 표준 라이브러리의 구성 요소로 코드를 고쳐 쓰면 장기적인 이점이 있다. 첫째, {anchorName MyReaderT}`ReaderT`를 아는 독자는 {anchorName ConfigIO}`ConfigIO`의 {anchorName ConfigIO}`Monad` 인스턴스를 분석해 모나드의 의미부터 거꾸로 추론할 필요가 없다. 이미 아는 대로 이해하면 된다. 둘째, 각 디렉터리의 파일 수를 세서 마지막에 출력하는 상태 효과처럼 모나드에 새 효과를 더할 때 수정할 코드가 훨씬 적다. 라이브러리의 모나드 변환기와 {anchorName MonadLiftReaderT}`MonadLift` 인스턴스가 잘 어울리기 때문이다. 마지막으로 표준 라이브러리의 타입 클래스들을 이용하면 변환기의 적용 순서 같은 세부 사항을 몰라도 여러 모나드에서 동작하는 다형 코드를 작성할 수 있다. 어떤 함수는 어느 모나드에서나 동작한다. 그와 마찬가지로, 구체적인 모나드가 상태나 예외를 _어떻게_ 제공하는지는 명시하지 않고 특정 타입의 상태나 예외를 제공하는 모든 모나드에서 동작하는 함수도 작성할 수 있다.

# 연습문제
%%%
tag := "reader-io-exercises"
%%%

## 점으로 시작하는 파일의 표시 여부 정하기
%%%
tag := "Functional-Programming-in-Lean--Monad-Transformers--Combining-IO-and-Reader--Exercises--Controlling-the-Display-of-Dotfiles"
%%%

이름이 점({lit}`'.'`)으로 시작하는 파일은 버전 관리 메타데이터나 설정 파일처럼 평소에는 숨겨 두는 파일인 경우가 많다. 이름이 점으로 시작하는 파일을 표시하거나 숨길 수 있도록 {lit}`doug`를 수정하라. 명령줄 옵션 {lit}`-a`로 표시 여부를 정하게 하라.

## 시작 디렉터리를 인수로 받기
%%%
tag := "Functional-Programming-in-Lean--Monad-Transformers--Combining-IO-and-Reader--Exercises--Starting-Directory-as-Argument"
%%%

시작 디렉터리를 명령줄 인수로 하나 더 받도록 {lit}`doug`를 수정하라.
