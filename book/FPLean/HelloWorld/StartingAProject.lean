module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples/second-lake/greeting"
set_option verso.exampleModule "Main"

#doc (Manual) "프로젝트 시작하기" =>
%%%
file := "Starting-a-Project"
tag := "starting-a-project"
%%%

Lean 프로그램의 규모가 커지면 프로그램을 미리 컴파일해 실행 파일을 만드는 방식이 더 매력적이다.
다른 언어에서처럼 Lean에도 여러 파일로 이루어진 패키지를 빌드하고 의존성을 관리하는 도구가 있다.
Lean의 표준 빌드 도구는 Lake다. 이름은 ‘Lean Make’에서 따왔다.
Lake는 보통 TOML 파일로 설정한다. 이 파일에는 의존성과 무엇을 빌드할지를 선언적으로 적는다.
더 복잡한 설정이 필요하면 Lean 자체를 써도 된다.

# 첫걸음
%%%
tag := "lake-new"
%%%


Lake 프로젝트를 시작하려면 {lit}`greeting`이라는 파일이나 디렉터리가 없는 디렉터리에서 {command lake "first-lake"}`lake new greeting`을 실행한다.
그러면 {lit}`greeting`이라는 디렉터리가 생기고 그 안에는 다음 파일들이 들어 있다.

 * {lit}`Main.lean`은 Lean 컴파일러가 {lit}`main` 작업을 찾는 파일이다.
 * {lit}`Greeting.lean`과 {lit}`Greeting/Basic.lean`은 프로그램을 뒷받침할 라이브러리의 뼈대를 이룬다.
 * {lit}`lakefile.toml`에는 {lit}`lake`가 애플리케이션을 빌드하는 데 필요한 설정이 들어 있다.
 * {lit}`lean-toolchain`에는 프로젝트에서 쓸 Lean 버전의 식별자가 들어 있다.

또한 {lit}`lake new`는 프로젝트에 Git 저장소를 초기화하고, 중간 빌드 산출물을 무시하도록 {lit}`.gitignore` 파일을 설정한다.
보통 애플리케이션 로직은 대부분 라이브러리들에 나누어 두고 {lit}`Main.lean`에는 이들을 연결하는 짧은 코드만 둔다. 이 코드는 명령줄을 해석하고 애플리케이션의 핵심 로직을 실행하는 등의 일을 맡는다.
이미 있는 디렉터리 안에 프로젝트를 만들려면 {lit}`lake new` 대신 {lit}`lake init`을 실행한다.

처음에 라이브러리 파일 {lit}`Greeting/Basic.lean`에는 정의가 하나 들어 있다.
```file lake "first-lake/greeting/Greeting/Basic.lean" "Greeting/Basic.lean"
def hello := "world"
```

라이브러리 파일 {lit}`Greeting.lean`은 {lit}`Greeting/Basic.lean`을 불러온다.
```file lake "first-lake/greeting/Greeting.lean" "Greeting.lean"
-- This module serves as the root of the `Greeting` library.
-- Import modules here that should be built as part of the library.
import Greeting.Basic
```

따라서 {lit}`Greeting.lean`을 불러온 파일에서는 {lit}`Greeting/Basic.lean`에 있는 정의도 모두 쓸 수 있다.
{kw}`import` 문장에서 점은 디스크상의 디렉터리 구분에 해당한다.

실행 파일의 소스인 {lit}`Main.lean`에는 다음 내용이 들어 있다.
```file lake "first-lake/greeting/Main.lean" "Main.lean"
import Greeting

def main : IO Unit :=
  IO.println s!"Hello, {hello}!"
```

{lit}`Main.lean`은 {lit}`Greeting.lean`을 불러오고 {lit}`Greeting.lean`은 {lit}`Greeting/Basic.lean`을 불러오므로, {lit}`main`에서 {lit}`hello`의 정의를 쓸 수 있다.

패키지를 빌드하려면 {command lake "first-lake/greeting"}`lake build`를 실행한다.
화면에 빌드 명령들이 지나가고 나면 {lit}`.lake/build/bin`에 실행 파일이 생긴다.
{command lake "first-lake/greeting"}`./.lake/build/bin/greeting`을 실행한 결과는 {commandOut lake}`./.lake/build/bin/greeting`이다.
실행 파일을 직접 호출하는 대신 {lit}`lake exe`를 쓰면 필요할 때 먼저 빌드한 뒤 실행한다.
{command lake "first-lake/greeting"}`lake exe greeting`을 실행해도 결과는 {commandOut lake}`lake exe greeting`이다.


# Lake 설정 파일
%%%
tag := "lakefiles"
%%%

{lit}`lakefile.toml`은 하나의 *패키지*(package)를 기술한다. 패키지는 배포하기 위해 한데 모은 Lean 코드의 묶음으로, {lit}`npm`이나 {lit}`nuget` 패키지 또는 Rust의 크레이트와 비슷하다.
패키지 하나에 라이브러리와 실행 파일을 원하는 만큼 넣을 수 있다.
사용 가능한 설정 항목은 [Lake 문서](https://lean-lang.org/doc/reference/latest/find/?domain=Verso.Genre.Manual.section&name=lake-config-toml)에서 확인할 수 있다.
자동으로 생성된 {lit}`lakefile.toml`의 내용은 다음과 같다.
```file lake "first-lake/greeting/lakefile.toml" "lakefile.toml"
name = "greeting"
version = "0.1.0"
defaultTargets = ["greeting"]

[[lean_lib]]
name = "Greeting"

[[lean_exe]]
name = "greeting"
root = "Main"
```


초기 Lake 설정은 세 부분으로 이루어진다.
 * 파일 맨 위에 있는 _패키지_ 설정
 * {lit}`Greeting`이라는 _라이브러리_ 선언
 * {lit}`greeting`이라는 _실행 파일_ 선언

Lake 설정 파일 하나에는 패키지가 정확히 하나 들어가며, 의존성이나 라이브러리, 실행 파일은 원하는 만큼 선언할 수 있다.
관례적으로 패키지와 실행 파일 이름은 소문자로 시작하고 라이브러리 이름은 대문자로 시작한다.
의존성으로 선언할 대상은 다른 Lean 패키지다. 로컬에 있는 패키지도, 원격 Git 저장소에 있는 패키지도 가능하다.
Lake 설정 파일에서는 소스 파일 위치, 모듈 계층, 컴파일러 플래그 등을 지정할 수 있다. 보통은 기본값으로 충분하다.
Lean으로 작성한 설정 파일에는 다음 항목도 넣을 수 있다. _외부 라이브러리_는 다른 언어로 작성한 라이브러리로서 빌드 시 실행 파일에 정적으로 링크한다. _사용자 정의 대상_은 라이브러리나 실행 파일로 분류하기 어려운 빌드 대상이다. _스크립트_는 기본적으로 {moduleName}`main`과 비슷한 {moduleName}`IO` 작업이지만 패키지 설정의 메타데이터에도 접근할 수 있다.

라이브러리와 실행 파일, 사용자 정의 대상을 통틀어 *빌드 대상*(build target)이라고 한다.
{lit}`lake build`는 기본적으로 {lit}`defaultTargets` 목록에 지정된 대상을 빌드한다.
기본 대상이 아닌 항목을 빌드하려면 {lit}`lake build` 뒤에 대상 이름을 인수로 적는다.

# 라이브러리와 모듈 불러오기
%%%
tag := "libraries-and-imports"
%%%

Lean 라이브러리는 계층적으로 구성한 소스 파일의 모음이다. 각 파일에서 정의한 이름을 다른 파일에서 불러올 수 있으며, 이런 소스 파일을 *모듈*(module)이라고 한다.
기본적으로 라이브러리에는 라이브러리와 이름이 같은 루트 파일 하나가 있다.
우리 예제에서 {lit}`Greeting` 라이브러리의 루트 파일은 {lit}`Greeting.lean`이다.
{lit}`Main.lean`의 첫 줄인 {moduleTerm}`import Greeting` 덕분에 {lit}`Main.lean`에서 {lit}`Greeting.lean`의 내용을 쓸 수 있다.

{lit}`Greeting` 디렉터리를 만들어 그 안에 파일을 넣으면 라이브러리에 모듈을 더할 수 있다.
불러올 때는 디렉터리 구분자를 점으로 바꾸어 적는다.
예를 들어 {lit}`Greeting/Smile.lean` 파일을 만들고 다음 내용을 적으면
```file lake "second-lake/greeting/Greeting/Smile.lean" "Greeting/Smile.lean"
def Expression.happy : String := "a big smile"
```

{lit}`Main.lean`에서 다음과 같이 그 정의를 쓸 수 있다.
```file lake "second-lake/greeting/Main.lean" "Main.lean"
import Greeting
import Greeting.Smile

open Expression

def main : IO Unit :=
  IO.println s!"Hello, {hello}, with {happy}!"
```


모듈 이름의 계층과 이름 공간의 계층은 서로 독립적이다.
Lean에서 모듈은 코드를 배포하는 단위이고 이름 공간은 코드를 조직하는 단위다.
따라서 {lit}`Greeting.Smile` 모듈에 정의한 이름이 자동으로 {lit}`Greeting.Smile` 이름 공간에 들어가지는 않는다.
위 예의 {moduleName (module:=Greeting.Smile) (show:=happy)}`Expression.happy`는 {lit}`Expression` 이름 공간에 있다.
모듈에서는 원하는 이름 공간에 이름을 정의할 수 있고, 모듈을 불러오는 쪽에서는 그 이름 공간을 {kw}`open`으로 열지 선택할 수 있다.
{kw}`import`는 소스 파일의 내용을 쓸 수 있게 하는 명령이고, {kw}`open`은 현재 문맥에서 이름 공간의 이름을 접두어 없이 쓸 수 있게 하는 명령이다.

{moduleTerm}`open Expression` 덕분에 {moduleName}`main`에서는 {moduleName (module:=Greeting.Smile)}`Expression.happy`를 {moduleName}`happy`로 쓸 수 있다.
이름 공간을 _선택적으로_ 열어 일부 이름만 접두어 없이 쓸 수도 있다.
그러려면 원하는 이름들을 소괄호 안에 적는다.
예를 들어 {moduleTerm (module:=Aux)}`Nat.toFloat`는 자연수를 {moduleTerm (module:=Aux)}`Float` 값으로 변환한다. {moduleTerm (module:=Aux)}`open Nat (toFloat)`를 쓰면 {moduleName (module:=Aux)}`toFloat`라는 이름으로 이 함수를 쓸 수 있다.
