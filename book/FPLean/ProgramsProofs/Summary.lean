module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.ProgramsProofs.InsertionSort"

#doc (Manual) "요약" =>
%%%
tag := "programs-proofs-summary"
file := "Summary"
%%%

# 꼬리 재귀
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance--Summary--Tail-Recursion"
%%%

꼬리 재귀에서는 재귀 호출의 결과를 다른 계산에 쓰지 않고 곧바로 반환한다. 이런 호출을 _꼬리 호출_이라고 한다. 꼬리 호출은 호출 명령 대신 점프 명령으로 컴파일할 수 있고, 새 스택 프레임을 쌓는 대신 현재 프레임을 재사용할 수 있다는 점에서 중요하다. 사실상 꼬리 재귀 함수는 반복문이다.

재귀 함수를 더 빠르게 만드는 흔한 방법은 누산기 전달 방식으로 다시 작성하는 것이다. 재귀 호출의 결과로 해야 할 일을 호출 스택에 기억해 두는 대신 _누산기_라는 인수를 추가해 필요한 정보를 모은다. 예를 들어 리스트를 뒤집는 꼬리 재귀 함수의 누산기에는 이미 읽은 리스트 원소들이 역순으로 들어 있다.

Lean에서는 자기 자신을 꼬리 호출할 때만 반복문으로 최적화한다. 두 함수가 각각 마지막에 상대 함수를 꼬리 호출한다면 이런 최적화가 일어나지 않는다.

# 참조 카운팅과 제자리 갱신
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance--Summary--Reference-Counting-and-In-Place-Updates"
%%%

자바, C#, 대다수 자바스크립트 구현이 추적 방식의 가비지 컬렉터를 사용하는 데 비해 Lean은 참조 카운팅으로 메모리를 관리한다. 메모리에 저장된 값마다 그 값을 참조하는 다른 값의 수를 기록하는 필드가 있다. 참조가 생기거나 사라질 때마다 런타임 시스템이 이 수를 갱신한다. 파이썬, PHP, 스위프트도 참조 카운팅을 쓴다.

새 객체를 할당해 달라는 요청을 받으면 Lean 런타임은 참조 수가 곧 0이 될 기존 객체를 재활용할 수 있다. 또 {anchorName names}`Array.set`이나 {anchorName names}`Array.swap` 같은 배열 연산은 배열의 참조 수가 1이면 수정한 복사본을 새로 할당하지 않고 배열을 직접 수정한다. 배열에 대한 유일한 참조를 {anchorName names}`Array.swap`이 가지고 있다면 프로그램의 다른 어느 부분에서도 배열을 복사했는지 직접 고쳤는지 구분할 수 없다.

Lean에서 효율적인 코드를 작성하려면 꼬리 재귀를 활용하고, 큰 배열을 사용하면서 참조가 여럿 생기지 않도록 주의해야 한다. 꼬리 호출은 함수 정의만 보아도 알아낼 수 있지만 어떤 값을 참조하는 곳이 하나뿐인지 알려면 프로그램 전체를 읽어야 할 수도 있다. 중요한 위치에서 디버깅 보조 함수 {anchorName dbgTraceIfSharedSig}`dbgTraceIfShared`를 사용하면 값이 공유되는지 확인할 수 있다.

# 프로그램의 정확성 증명
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance--Summary--Proving-Programs-Correct"
%%%

프로그램을 누산기 전달 방식으로 다시 작성하거나 다른 방법으로 실행 속도를 높이면 코드를 이해하기가 더 어려워질 수 있다. 이때 올바르게 작동하는 이유가 더 잘 드러나는 원래 프로그램을 남겨 두고 최적화한 버전의 실행 가능한 명세로 활용하면 좋다. Lean에서도 다른 언어와 마찬가지로 단위 테스트 등의 기법을 쓸 수 있다. 게다가 두 함수가 _가능한 모든_ 입력에서 같은 결과를 돌려준다는 사실을 수학적으로 증명할 수도 있다.

두 함수가 같음을 증명할 때는 보통 함수 외연성({kw}`funext` 택틱)을 이용한다. 모든 입력에서 같은 값을 반환하는 두 함수는 같다는 원리다. 재귀 함수라면 두 함수의 출력이 같다는 것을 보이는 데 대개 귀납법이 알맞다. 보통 함수 정의에서 어느 특정 인수를 따라 재귀 호출을 하므로 그 인수에 대해 귀납법을 적용하면 좋다. 때로는 귀납 가정이 충분히 강하지 않다. 이때는 어떻게 정리를 일반화해야 충분히 강한 귀납 가정을 얻을 수 있을지 생각해야 한다. 특히 원래 함수와 누산기 전달 버전이 동등하다는 사실을 증명하려면 누산기의 임의의 초깃값과 원래 함수의 최종 결과 사이의 관계를 정리로 서술해야 한다.

# 안전한 배열 인덱스
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance--Summary--Safe-Array-Indices"
%%%

{anchorTerm names}`Fin n`은 {anchorName names}`n`보다 작은 자연수의 타입이다. {anchorName names}`Fin`은 ‘유한하다’는 뜻의 영어 단어 ‘finite’의 약자다. 서브타입과 마찬가지로 {anchorTerm names}`Fin n`은 {anchorName names}`Nat` 값 하나와 그 {anchorName names}`Nat` 값이 {anchorName names}`n`보다 작다는 증명을 담는 구조체다. {anchorTerm names}`Fin 0` 타입에는 값이 없다.

{anchorName names}`arr`의 타입이 {anchorTerm names}`Array α`라면 {anchorTerm names}`Fin arr.size`에 담긴 수는 언제나 {anchorName names}`arr`의 유효한 인덱스다.

Lean은 {anchorName names}`Fin`에 대해 자주 쓰는 수치 타입 클래스 대부분의 인스턴스를 제공한다. {anchorName names}`Fin`의 {anchorName names}`OfNat` 인스턴스는 주어진 수가 {anchorName names}`Fin`에 담을 수 있는 범위를 넘어도 컴파일 오류를 내지 않고 모듈러 산술을 사용한다.

# 임시 증명
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance--Summary--Provisional-Proofs"
%%%

때로는 실제 증명을 작성하기 전에 명제가 이미 증명되었다고 가정해 보면 유용하다. 예를 들어 다른 증명에서 치환할 때, 배열 접근이 안전한지 확인할 때, 재귀 호출의 인수가 원래 인수보다 작음을 보일 때 그 명제가 정말 필요한지 먼저 알아볼 수 있다. 공들여 증명한 뒤에야 다른 명제가 더 유용했으리라는 사실을 깨달으면 허탈하다.

{anchorTerm names}`sorry` 택틱을 쓰면 Lean이 그 명제를 실제로 증명한 것처럼 임시로 받아들인다. C#에서 아직 구현하지 않은 메서드가 {CSharp}`NotImplementedException`을 던지도록 해 두는 것과 비슷하다. Lean은 {anchorTerm names}`sorry`에 의존하는 증명에 경고를 표시한다.

주의하자! {anchorTerm names}`sorry`는 거짓인 명제를 포함해 _어떤_ 명제든 증명한 것으로 처리한다. {anchorTerm names}`3 < 2`을 이런 식으로 증명하면 범위를 벗어나는 배열 접근이 실행 시점까지 남아 프로그램이 예기치 않게 중단될 수 있다. 개발 중에 {anchorTerm names}`sorry`를 쓰면 편리하지만 코드에 남겨 두는 것은 위험하다.

# 종료성 증명
%%%
tag := "Functional-Programming-in-Lean--Programming___-Proving___-and-Performance--Summary--Proving-Termination"
%%%

재귀 함수가 구조적 재귀를 따르지 않으면 Lean이 자동으로 종료 여부를 판단하지 못할 수 있다. 이때 함수에 {kw}`partial` 표시를 붙이는 방법도 있지만, 함수가 종료한다는 증명을 제공할 수도 있다.

부분 함수에는 큰 단점이 있다. 타입 검사나 증명 도중에 정의를 펼칠 수 없다. 따라서 이런 함수에는 대화형 정리 증명기로서 Lean의 장점을 살리기 어렵다. 게다가 종료할 것으로 기대하는 함수가 실제로 언제나 종료함을 보이면 버그의 원인도 하나 줄어든다.

함수 끝에 {kw}`termination_by` 절을 붙여 재귀 함수가 종료하는 근거를 지정할 수 있다. 이 절에서는 함수의 인수들로부터 재귀 호출마다 더 작아져야 하는 식을 만든다. 배열의 크기와 점점 커지는 인덱스의 차이, 재귀 호출마다 절반으로 나누는 리스트의 길이, 또는 재귀 호출마다 둘 중 정확히 하나가 짧아지는 리스트 쌍 등이 그 예다.

Lean은 자동 증명 기능으로 호출마다 식이 작아진다는 것을 알아내기도 한다. 하지만 많은 프로그램에서는 직접 증명해야 한다. 이런 증명은 {kw}`have`로 제공할 수 있다. {kw}`let`과 비슷하지만 지역적으로 값을 정의하기보다 증명을 제공하는 데 쓰는 구문이다.

재귀 함수를 작성할 때는 먼저 {kw}`partial`로 선언한 뒤 올바른 결과가 나올 때까지 테스트하며 디버깅하는 방법이 좋다. 다음으로 {kw}`partial`을 지우고 {kw}`termination_by` 절을 붙인다. 증명이 필요한 재귀 호출마다 Lean이 오류를 표시하고 증명할 명제를 알려 준다. 각 명제를 {kw}`have`로 추가하고 증명 자리에 {anchorTerm names}`sorry`를 넣어 보자. Lean이 프로그램을 받아들이고 테스트도 여전히 통과하면, 마지막으로 Lean이 요구하는 정리들을 실제로 증명한다. 이렇게 하면 버그가 있는 프로그램의 종료성을 증명하느라 시간을 허비하지 않을 수 있다.
