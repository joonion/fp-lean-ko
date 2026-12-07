module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads.IO"

#doc (Manual) "IO 모나드" =>
%%%
file := "The-IO-Monad"
tag := "io-monad"
%%%

모나드로서의 {anchorName names}`IO`는 {ref "running-a-program"}[프로그램 실행하기]에서 설명한 두 관점으로 이해할 수 있다. 어느 관점으로 보든 {anchorName names}`IO`에서 {anchorName names}`pure`와 {anchorName names}`bind`가 무엇을 뜻하는지 이해하는 데 도움이 된다.

첫 번째 관점에서 {anchorName names}`IO` 작업은 Lean의 런타임 시스템에 내리는 지시다. 예를 들어 “이 파일 디스크립터에서 문자열을 읽은 다음, 그 문자열을 인수로 순수 Lean 코드를 다시 호출하라”는 지시일 수 있다. 이는 운영체제 쪽에서 프로그램을 바라보는 _외부_ 관점이다. 이 관점에서 {anchorName names}`pure`는 런타임 시스템에 아무 효과도 요청하지 않는 {anchorName names}`IO` 작업이다. {anchorName names}`bind`는 효과가 있을 수 있는 연산 하나를 먼저 실행한 다음 그 결과값으로 나머지 프로그램을 호출하라고 지시한다.

두 번째 관점에서 {anchorName names}`IO` 작업은 세계 전체를 변환한다. {anchorName names}`IO` 작업은 하나뿐인 세계를 인수로 받아 변화한 세계를 반환하므로 사실 순수하다. 이는 Lean 안에서 {anchorName names}`IO`를 표현하는 방식에 해당하는 _내부_ 관점이다. Lean은 세계를 토큰으로 표현하며, {anchorName names}`IO` 모나드는 토큰 하나를 정확히 한 번씩만 쓰도록 구성되어 있다.

어떻게 동작하는지 보려면 정의를 한 겹씩 펼쳐 보면 좋다. {kw}`#print` 명령은 Lean 데이터 타입과 정의가 내부적으로 어떻게 생겼는지 보여 준다. 예를 들어 다음 명령을 입력하면
```anchor printNat
#print Nat
```
이런 결과가 나온다.
```anchorInfo printNat
inductive Nat : Type
number of parameters: 0
constructors:
Nat.zero : Nat
Nat.succ : Nat → Nat
```
다음 명령을 입력하면
```anchor printStringToLower
#print String.toLower
```
이런 결과가 나온다.
```anchorInfo printStringToLower
def String.toLower : String → String :=
fun s => String.map Char.toLower s
```

{kw}`#print`의 출력에는 이 책에서 아직 소개하지 않은 Lean 기능이 나타나기도 한다. 예를 들어 다음 명령을 입력하면
```anchor printListHeadHuh
#print List.head?
```
이런 결과가 나온다.
```anchorInfo printListHeadHuh
def List.head?.{u} : {α : Type u} → List α → Option α :=
fun {α} x =>
  match x with
  | [] => none
  | a :: tail => some a
```
정의 이름 뒤에 {lit}`.{u}`가 붙고 타입에 {anchorTerm names}`Type` 대신 {anchorTerm names}`Type u`라고 적혀 있다. 지금은 이 부분을 넘어가도 좋다.

{anchorName names}`IO`의 정의를 출력해 보면 더 간단한 구조를 바탕으로 정의했음을 알 수 있다.
```anchor printIO
#print IO
```
```anchorInfo printIO
@[reducible] def IO : Type → Type :=
EIO IO.Error
```
{anchorName printIOError}`IO.Error`는 {anchorName names}`IO` 작업에서 던질 수 있는 모든 오류를 나타낸다.
```anchor printIOError
#print IO.Error
```
```anchorInfo printIOError
inductive IO.Error : Type
number of parameters: 0
constructors:
IO.Error.alreadyExists : Option String → UInt32 → String → IO.Error
IO.Error.otherError : UInt32 → String → IO.Error
IO.Error.resourceBusy : UInt32 → String → IO.Error
IO.Error.resourceVanished : UInt32 → String → IO.Error
IO.Error.unsupportedOperation : UInt32 → String → IO.Error
IO.Error.hardwareFault : UInt32 → String → IO.Error
IO.Error.unsatisfiedConstraints : UInt32 → String → IO.Error
IO.Error.illegalOperation : UInt32 → String → IO.Error
IO.Error.protocolError : UInt32 → String → IO.Error
IO.Error.timeExpired : UInt32 → String → IO.Error
IO.Error.interrupted : String → UInt32 → String → IO.Error
IO.Error.noFileOrDirectory : String → UInt32 → String → IO.Error
IO.Error.invalidArgument : Option String → UInt32 → String → IO.Error
IO.Error.permissionDenied : Option String → UInt32 → String → IO.Error
IO.Error.resourceExhausted : Option String → UInt32 → String → IO.Error
IO.Error.inappropriateType : Option String → UInt32 → String → IO.Error
IO.Error.noSuchThing : Option String → UInt32 → String → IO.Error
IO.Error.unexpectedEof : IO.Error
IO.Error.userError : String → IO.Error
```
{anchorTerm names}`EIO ε α`는 {anchorName names}`ε` 타입의 오류로 끝나거나 성공해서 {anchorName names}`α` 타입의 값을 내는 {anchorName names}`IO` 작업을 나타낸다. 즉 {anchorTerm names}`Except ε` 모나드처럼 {anchorName names}`IO` 모나드에서도 오류 처리와 예외를 정의할 수 있다.

한 겹 더 펼쳐 보면 {anchorName names}`EIO` 자체도 더 간단한 구조로 정의되어 있다.
```anchor printEIO
#print EIO
```
```anchorInfo printEIO
def EIO : Type → Type → Type :=
fun ε α => EST ε IO.RealWorld α
```
{anchorName printEStateM}`EST` 모나드는 오류와 상태를 모두 다룬다. {anchorName names}`Except`와 {anchorName State (module := Examples.Monads)}`State`를 조합한 것과 비슷하다. 이 모나드는 또 다른 타입 {anchorName printEStateMResult}`EST.Out`를 이용해 정의한다.
```anchor printEStateM
#print EST
```
```anchorInfo printEStateM
def EST : Type → Type → Type → Type :=
fun ε σ α => Void σ → EST.Out ε σ α
```
즉 {anchorTerm EStateMNames}`EST ε σ α` 타입의 프로그램은 {anchorName EStateMNames}`σ` 타입의 초기 상태를 받아 {anchorTerm EStateMNames}`EST.Out ε σ α`를 반환하는 함수다. 상태를 감싸는 타입 {anchorName VoidSigma}`Void`는 내부 기본 요소로, 컴파일된 코드에서는 그 값을 지운다. {anchorTerm VoidSigma}`Void σ`의 표현은 {anchorName save (module:=Examples.Monads)}`Unit`의 표현과 같다.

{anchorName EStateMNames}`EST.Out`의 정의는 {anchorName names}`Except`와 무척 비슷하다. 성공적으로 종료했음을 나타내는 생성자 하나와 오류를 나타내는 생성자 하나가 있다.
```anchor printEStateMResult
#print EST.Out
```
```anchorInfo printEStateMResult
inductive EST.Out : Type → Type → Type → Type
number of parameters: 3
constructors:
EST.Out.ok : {ε σ α : Type} → α → Void σ → EST.Out ε σ α
EST.Out.error : {ε σ α : Type} → ε → Void σ → EST.Out ε σ α
```
{anchorTerm Except (module:=Examples.Monads)}`Except ε α`와 마찬가지로 {anchorName names (show := ok)}`EST.Out.ok` 생성자에는 {anchorName Except (module:=Examples.Monads)}`α` 타입의 결과가 들어 있고 {anchorName names (show := error)}`EST.Out.error` 생성자에는 {anchorName Except (module:=Examples.Monads)}`ε` 타입의 예외가 들어 있다. {anchorName names}`Except`와 다른 점은 두 생성자 모두 계산의 최종 상태를 담는 필드가 하나 더 있다는 것이다.

{anchorTerm names}`EST ε σ`의 {anchorName names}`Monad` 인스턴스에는 {anchorName names}`pure`와 {anchorName names}`bind`가 필요하다. {anchorName State (module:=Examples.Monads)}`State`에서처럼 {anchorName names}`EST`의 {anchorName names}`pure` 구현은 초기 상태를 받아 그대로 반환한다. 또 {anchorName names}`Except`에서처럼 인수를 {anchorName names (show := ok)}`EST.Out.ok` 생성자에 담아 반환한다.
```anchor printEStateMpure
#print EST.pure
```
```anchorInfo printEStateMpure
protected def EST.pure : {α ε σ : Type} → α → EST ε σ α :=
fun {α ε σ} a s => EST.Out.ok a s
```
{kw}`protected`라는 표시가 있으면 {anchorName names}`EST` 이름 공간을 열어도 전체 이름 {anchorName printEStateMpure}`EST.pure`를 써야 한다.

마찬가지로 {anchorName names}`EST`의 {anchorName names}`bind`는 인수로 초기 상태를 받아 첫 번째 작업에 넘긴다. 그런 다음 {anchorName names}`Except`의 {anchorName names}`bind`처럼 결과가 오류인지 검사한다. 오류이면 그대로 반환하고 {anchorName names}`bind`의 두 번째 인수는 쓰지 않는다. 성공이면 계산 결과값과 계산을 마친 상태를 모두 두 번째 인수에 넘긴다.
```anchor printEStateMbind
#print EST.bind
```
```anchorInfo printEStateMbind
protected def EST.bind : {ε σ α β : Type} → EST ε σ α → (α → EST ε σ β) → EST ε σ β :=
fun {ε σ α β} x f s =>
  match x s with
  | EST.Out.ok a s => f a s
  | EST.Out.error e s => EST.Out.error e s
```

정리하면 {anchorName names}`IO`는 상태와 오류를 함께 추적하는 모나드다. 발생할 수 있는 오류는 {anchorName printIOError}`IO.Error` 데이터 타입으로 정하며, 이 타입의 생성자들은 프로그램에서 생길 수 있는 여러 문제를 나타낸다. 상태에는 현실 세계를 나타내는 {anchorTerm RealWorld}`IO.RealWorld` 타입을 쓴다. 각각의 기본 {anchorName names}`IO` 작업은 이 세계를 받아 새로운 세계를 오류 또는 결과와 쌍으로 반환한다. {anchorName names}`IO`에서 {anchorName names}`pure`는 세계를 그대로 반환하고 {anchorName names}`bind`는 한 작업에서 바뀐 세계를 다음 작업으로 전달한다.

우주 전체가 컴퓨터 메모리에 들어갈 수는 없으므로 작업 사이에 오가는 세계는 하나의 표현일 뿐이다. 세계 토큰을 다시 쓰지만 않으면 이 표현은 안전하다. {anchorTerm RealWorld}`IO.RealWorld`는 단순한 기본 타입으로 {anchorName VoidSigma}`Void` 안에서만 쓰이므로 실행 시 아무런 표현도 필요하지 않다.
