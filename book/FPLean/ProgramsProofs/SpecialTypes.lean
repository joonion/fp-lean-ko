module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.SpecialTypes"

#doc (Manual) "특별한 표현을 쓰는 타입" =>
%%%
tag := "runtime-special-types"
file := "Special-Types"
%%%

데이터가 메모리에 어떻게 표현되는지 이해하는 것은 중요하다. 보통은 데이터 타입의 정의를 보면 그 표현을 알 수 있다. 각 생성자는 메모리의 객체 하나에 대응하고, 객체 헤더에는 태그와 참조 수가 들어 있다. 생성자의 각 인수는 다른 객체를 가리키는 포인터로 표현된다. 따라서 {anchorName all}`List`는 실제로 연결 리스트이고, {kw}`structure`에서 필드를 꺼낼 때는 실제로 포인터 하나를 따라간다.

다만 이 원칙에는 중요한 예외가 있다. 컴파일러가 특별히 처리하는 타입이 있기 때문이다. 예를 들어 {anchorName all}`UInt32`는 {anchorTerm all}`Fin (2 ^ 32)`로 정의되지만 실행할 때는 기계 워드를 사용하는 네이티브 구현으로 대체된다. 마찬가지로 {anchorName all}`Nat`의 정의만 보면 {anchorTerm all}`List Unit`과 비슷하게 구현될 것 같지만, 실제로는 충분히 작은 수는 기계 워드에 직접 담고 큰 수에는 효율적인 임의 정밀도 산술 라이브러리를 사용한다. Lean 컴파일러는 패턴 매칭을 쓰는 정의를 이 표현에 맞는 연산으로 변환한다. 덧셈이나 뺄셈 호출도 내부 산술 라이브러리의 빠른 연산으로 바꾼다. 덧셈 시간이 더하는 수의 크기에 비례해서는 곤란하지 않겠는가.

이처럼 특별한 표현을 쓰는 타입을 다룰 때는 주의할 점이 있다. 이런 타입 대부분은 컴파일러가 특별히 처리하는 {kw}`structure`로 정의된다. 생성자나 필드 접근자를 직접 사용하면 효율적인 실행용 표현과 증명에 알맞은 표현 사이에서 비용이 큰 변환이 일어날 수 있다.

예를 들어 배열은 연결 리스트를 감싸는 구조체로 정의되지만 컴파일된 코드에서는 효율적인 동적 배열로 표현된다. 리스트에 생성자 {moduleName}`Array.mk`를 적용하면 리스트를 동적 배열로 변환하므로 선형 시간이 든다. 필드 접근자 {anchorName sequences}`toList`는 배열을 다시 연결 리스트로 변환하므로 이 역시 선형 시간이 든다. {anchorName sequences}`Array`를 이렇게 정의한 것은 오로지 배열에 관한 증명을 쉽게 하기 위해서다. 실제로 실행할 코드에서는 이런 변환을 피해야 한다. 마찬가지로 {anchorName all}`String`은 바이트 배열과 그 바이트열이 올바른 UTF-8이라는 증명을 담는 구조체로 정의된다. 하지만 실행 시 표현에는 문자열의 문자 수를 저장해 두는 필드도 있다. 생성자는 유효한 바이트 배열에만 적용할 수 있으므로 바이트열이 UTF-8인지 다시 검사할 필요는 없지만, 문자 수를 계산하는 데는 선형 시간이 든다. 접근자 {anchorName StringDetail}`toByteArray`는 새 바이트 배열을 할당하고 원래 바이트를 복사하므로 시간과 공간이 모두 바이트 수에 비례한다. 컴파일러는 기본 문자열 연산 상당수를 효율적인 구현으로 바꾼다. 이 구현은 가능하면 새 문자열을 할당하는 대신 기존 문자열의 실행 시 표현을 직접 수정한다.


타입 자체와 명제의 증명은 컴파일된 코드에서 완전히 지워진다. 따라서 공간을 전혀 차지하지 않고, 증명 과정에서 수행했을 계산도 함께 사라진다. 증명할 때는 배열을 귀납적으로 정의한 리스트로 다루는 편리한 인터페이스를 활용할 수 있다. 배열의 성질을 귀납법으로 증명해도 프로그램을 실행할 때 느린 변환을 거칠 필요가 없다. 이런 내장 타입에서는 증명하기 편한 논리적 표현을 쓰면서도 프로그램을 빠르게 실행할 수 있다.

구조체 타입에서 타입이나 증명을 제외한 필드가 하나뿐이면 실행 시에는 생성자 자체가 사라지고 그 인수 하나만 남는다. 즉 서브타입의 표현은 바탕 타입과 똑같아서 한 단계 더 간접 참조할 일이 없다. 마찬가지로 메모리에서 {anchorName all}`Fin`은 그저 {anchorName all}`Nat`이다. 용도가 다른 {anchorName all}`Nat`이나 {anchorName all}`String`을 구분하려고 단일 필드 구조체로 감싸도 성능상 손해가 없다. 생성자의 인수가 모두 타입이나 증명이거나 아예 인수가 없다면 이때도 생성자가 사라진다. 포인터가 들어갈 자리에 상숫값을 직접 넣는다. 따라서 {anchorName all}`true`, {anchorName all}`false`, {anchorName all}`none`은 힙에 할당된 객체를 가리키는 포인터가 아니라 상숫값이다.


다음 타입들은 특별한 표현을 쓴다.

:::table +header
*
  * 타입
  * 논리적 표현
  * 실행 시 표현

*
  * {anchorName all}`Nat`
  * {anchorTerm all}`Nat.succ`마다 포인터가 하나씩 있는 단항 표현
  * 효율적인 임의 정밀도 정수

*
  * {anchorName all}`Int`
  * 음이 아닌 쪽과 음수 쪽 생성자가 각각 {anchorName all}`Nat` 값을 담는 합 타입
  * 효율적인 임의 정밀도 정수

*
  * {anchorTerm all}`BitVec w`
  * 상한이 $`2^w`인 {anchorName all}`Fin`
  * 효율적인 임의 정밀도 정수

*
  * {anchorName all}`UInt8`, {anchorName all}`UInt16`, {anchorName all}`UInt32`, {anchorName all}`UInt64`, {anchorName all}`USize`
  * 해당 비트 폭의 비트 벡터
  * 고정 정밀도 기계 정수

*
  * {anchorName all}`Int8`, {anchorName all}`Int16`, {anchorName all}`Int32`, {anchorName all}`Int64`, {anchorName all}`ISize`
  * 같은 비트 폭의 부호 없는 정수를 감싼 값
  * 고정 정밀도 기계 정수

*
  * {anchorName all}`Char`
  * {anchorName all}`UInt32` 값과 그 값이 유효한 코드 포인트라는 증명
  * 일반 문자

*
  * {anchorName all}`String`
  * {anchorTerm StringDetail}`toByteArray` 필드에 {anchorTerm StringDetail}`ByteArray`를 담고 그 배열이 올바른 UTF-8이라는 증명도 담는 구조체
  * UTF-8로 인코딩한 문자열과 문자 수

*
  * {anchorTerm sequences}`Array α`
  * {anchorName sequences}`toList` 필드에 {anchorTerm sequences}`List α`를 담는 구조체
  * {anchorName sequences}`α` 값을 가리키는 포인터를 연속해서 저장한 배열

*
  * {anchorTerm all}`Sort u`
  * 타입
  * 완전히 지워짐

*
  * 명제의 증명
  * 명제를 증거의 타입으로 보았을 때 그 타입이 나타내는 데이터
  * 완전히 지워짐
:::


# 연습문제
%%%
tag := "runtime-special-types-exercise"
%%%

앞서 본 {ref "positive-numbers"}[{anchorName Pos (module := Examples.Classes)}`Pos`의 정의]는 Lean이 {anchorName all}`Nat`를 효율적인 타입으로 컴파일한다는 점을 활용하지 않는다. 실행 시 표현은 사실상 연결 리스트다. 대신 {ref "subtypes"}[서브타입을 처음 소개한 절]에서 살펴본 방식으로 서브타입을 정의하면 내부에서 Lean의 빠른 {anchorName all}`Nat` 타입을 쓸 수 있다. 실행 시에는 증명이 지워진다. 그러면 구조체에 데이터 필드가 하나만 남아 그 필드 자체로 표현된다. 따라서 {anchorName Pos (module := Examples.Classes)}`Pos`의 새 표현은 {anchorName all}`Nat`의 표현과 같다.

정리 {anchorTerm all}`∀ {n k : Nat}, n ≠ 0 → k ≠ 0 → n + k ≠ 0`을 증명한 뒤, {anchorName Pos (module := Examples.Classes)}`Pos`의 새 표현에 대해 {anchorName all}`ToString`과 {anchorName all}`Add` 인스턴스를 정의하라. 이어서 필요한 정리들을 증명하며 {anchorName all}`Mul` 인스턴스를 정의하라.
