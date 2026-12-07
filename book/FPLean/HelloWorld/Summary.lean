module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External


open FPLean


set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.HelloWorld"

#doc (Manual) "요약" =>
%%%
file := "Summary"
tag := "hello-world-summary"
%%%

# 평가와 실행
%%%
tag := "Functional-Programming-in-Lean--Hello___-World___--Summary--Evaluation-vs-Execution"
%%%

파일을 읽거나 예외를 던지거나 산업용 기계를 가동하는 일처럼 프로그램이 실행되는 동안 수학식의 평가 외에 일어나는 일을 부수 효과라고 한다.
대다수 언어와 달리 Lean에서는 식을 평가하는 동안 부수 효과가 일어나지 않는다.
Lean의 {moduleName}`IO` 타입은 부수 효과를 사용하는 프로그램이 무엇을 수행할지 _기술하는 값_의 타입이다.
런타임 시스템이 이 값에 따라 작업을 실행하고, 구체적인 계산이 필요할 때는 Lean의 식 평가기를 호출한다.
{moduleTerm}`IO α` 타입의 값을 _{moduleName}`IO` 작업_이라고 한다.
가장 간단한 예인 {moduleName}`pure`는 인수를 그대로 반환하는 작업을 만들며, 이 작업은 부수 효과를 일으키지 않는다.

{moduleName}`IO` 작업을 세계 전체를 인수로 받아 부수 효과가 일어난 뒤의 새 세계를 반환하는 함수로 이해할 수도 있다.
내부적으로는 {moduleName}`IO` 라이브러리가 세계가 복제되거나 새로 생기거나 사라지지 않도록 보장한다.
우주 전체를 메모리에 담을 수 없으니 이 모형을 그대로 구현할 수는 없지만, 프로그램에서 차례로 전달하는 토큰으로 현실 세계를 나타낼 수는 있다.

프로그램이 시작되면 {anchorName MainTypes}`main`이라는 {moduleName}`IO` 작업을 실행한다.
{anchorName MainTypes}`main`의 타입은 다음 세 가지 중 하나다.
 * {anchorTerm MainTypes}`main : IO Unit`은 명령줄 인수를 읽을 수 없고 항상 종료 코드 {anchorTerm MainTypes}`0`을 반환하는 간단한 프로그램에 쓴다.
 * {anchorTerm MainTypes}`main : IO UInt32`는 명령줄 인수를 받지 않지만 성공이나 실패를 알릴 수 있는 프로그램에 쓴다.
 * {anchorTerm MainTypes}`main : List String → IO UInt32`는 명령줄 인수를 받고 성공이나 실패를 알리는 프로그램에 쓴다.


# {lit}`do` 표기법
%%%
tag := "Functional-Programming-in-Lean--Hello___-World___--Summary--do--Notation"
%%%

Lean 표준 라이브러리는 파일을 읽고 쓰거나 표준 입출력을 사용하는 등의 효과를 나타내는 기본 {moduleName}`IO` 작업을 제공한다.
이런 기본 {moduleName}`IO` 작업을 더 큰 {moduleName}`IO` 작업으로 조합할 때는 {kw}`do` 표기법을 쓴다. 이는 부수 효과가 있는 프로그램을 기술하기 위한 내장 도메인 특화 언어다.
{kw}`do` 식에는 _문장_을 차례로 적는다. 문장은 다음 중 하나다.
 * {moduleName}`IO` 작업을 나타내는 식
 * {kw}`let`과 {lit}`:=`를 쓰는 일반 지역 정의. 정의한 이름은 주어진 식의 값을 가리킨다.
 * {kw}`let`과 {lit}`←`를 쓰는 지역 정의. 정의한 이름은 주어진 식의 값인 작업을 실행한 결과를 가리킨다.

{kw}`do`로 작성한 {moduleName}`IO` 작업은 한 문장씩 차례로 실행한다.

또한 {kw}`do` 바로 아래에 문장으로 쓰인 {kw}`if` 식과 {kw}`match` 식에서는 각 분기에 자체 {kw}`do`가 있다고 간주한다.
{kw}`do` 식에서 소괄호 바로 안에 왼쪽 화살표를 쓴 식이 _중첩 작업_이다.
Lean 컴파일러는 중첩 작업을 가장 가까운 바깥 {kw}`do` 블록으로 끌어올리고 결과에 고유한 이름을 붙인다. 이 블록은 {kw}`match`나 {kw}`if` 식의 분기에 암시적으로 생긴 블록일 수도 있다.
중첩 작업이 원래 있던 자리에는 그 이름이 들어간다.


# 프로그램 컴파일하고 실행하기
%%%
tag := "Functional-Programming-in-Lean--Hello___-World___--Summary--Compiling-and-Running-Programs"
%%%

{moduleName}`main` 정의가 있는 파일 하나로 이루어진 Lean 프로그램은 {lit}`lean --run FILE`로 실행할 수 있다.
간단한 프로그램은 이렇게 시작하면 편하지만 대개는 시간이 지나면서 파일이 여럿인 프로젝트로 자라고, 실행하기 전에 컴파일하게 된다.

Lean 프로젝트는 _패키지_ 단위로 구성한다. 패키지에는 라이브러리와 실행 파일, 의존성 정보와 빌드 설정이 들어간다.
Lean 빌드 도구인 Lake로 패키지를 기술한다.
새 디렉터리에 Lake 패키지를 만들려면 {lit}`lake new`를, 현재 디렉터리에 만들려면 {lit}`lake init`을 쓴다.
Lake의 패키지 설정도 도메인 특화 언어의 한 예다.
프로젝트를 빌드할 때는 {lit}`lake build`를 쓴다.

# 부분 함수
%%%
tag := "Functional-Programming-in-Lean--Hello___-World___--Summary--Partiality"
%%%

식의 평가가 수학적 모형을 따른다는 것은 모든 식에 값이 있어야 한다는 뜻이기도 하다.
따라서 데이터 타입의 생성자 일부를 빠뜨린 불완전한 패턴 매칭이나 무한 루프에 빠질 수 있는 프로그램은 허용되지 않는다.
Lean은 모든 {kw}`match` 식이 가능한 경우를 빠짐없이 다루는지 검사하고, 모든 재귀 함수가 구조적으로 재귀하거나 명시적인 종료 증명을 갖추었는지 확인한다.

하지만 POSIX 스트림처럼 끝없이 이어질 수 있는 데이터를 처리하는 프로그램은 실제로 끝없이 반복할 수 있어야 한다.
이럴 때를 위해 Lean은 정의에 {kw}`partial`을 표시한 함수에는 종료를 요구하지 않는다.
대신 제약이 따른다. Lean에서 타입은 일급 값이므로 함수가 타입을 반환할 수도 있다.
하지만 타입 검사 중에는 부분 함수를 평가하지 않는다. 함수 안의 무한 루프 때문에 타입 검사기까지 무한 루프에 빠질 수 있기 때문이다.
게다가 수학 증명에서는 부분 함수의 정의를 들여다볼 수 없다. 따라서 부분 함수를 쓰는 프로그램은 형식적으로 증명하기가 훨씬 어렵다.
