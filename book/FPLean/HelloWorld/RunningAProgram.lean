module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "HelloName"

example_module Hello

#doc (Manual) "프로그램 실행하기" =>
%%%
file := "Running-a-Program"
tag := "running-a-program"
%%%

:::paragraph
Lean 프로그램을 실행하는 가장 간단한 방법은 Lean 실행 파일에 {lit}`--run` 옵션을 주는 것이다.
{lit}`Hello.lean`이라는 파일을 만들고 다음 내용을 입력한다.

```module (module:=Hello)
def main : IO Unit := IO.println "Hello, world!"
```
:::

:::paragraph
그런 다음 명령줄에서 다음과 같이 실행한다.

{command hello "simple-hello" "lean --run Hello.lean"}

프로그램은 {commandOut hello}`lean --run Hello.lean`를 출력하고 종료한다.
:::



# 인사 프로그램 뜯어보기
%%%
tag := "hello-world-parts"
%%%

{lit}`--run` 옵션으로 Lean을 실행하면 Lean은 프로그램의 {lit}`main` 정의를 호출한다.
명령줄 인수를 받지 않는 프로그램에서 {moduleName (module := Hello)}`main`의 타입은 {moduleTerm}`IO Unit`이어야 한다.
이 타입에는 화살표({lit}`→`)가 없으므로 {moduleName (module := Hello)}`main`은 함수가 아니다.
{moduleTerm}`main`은 호출하면 부수 효과를 일으키는 함수가 아니라, 실행할 효과를 기술한 값이다.

{ref "polymorphism"}[앞 장]에서 보았듯이 {moduleTerm}`Unit`는 가장 간단한 귀납적 타입이다.
인수를 받지 않는 생성자 {moduleTerm}`unit` 하나만 있다.
C 계열 언어에는 아무 값도 반환하지 않는 {CSharp}`void` 함수가 있다.
Lean에서는 모든 함수가 인수를 받아 값을 반환한다. 인수나 반환값에 담을 정보가 없을 때는 {moduleTerm}`Unit` 타입으로 그 사실을 나타낼 수 있다.
{moduleTerm}`Bool`이 정보 한 비트를 나타낸다면 {moduleTerm}`Unit`는 0비트의 정보를 나타낸다.

{moduleTerm}`IO α`는 실행하면 예외를 던지거나 {moduleTerm}`α` 타입의 값을 반환하는 프로그램의 타입이다.
실행 도중에는 부수 효과가 일어날 수 있다. 이런 프로그램을 *{moduleTerm}`IO` 작업*(IO action)이라고 한다.
Lean은 식의 _평가_와 {anchorTerm sig}`IO` 작업의 _실행_을 구별한다. 평가는 변수에 값을 대입하고 부분식을 축약하는 수학적 모형을 엄격히 따르며 부수 효과를 일으키지 않는다. 작업을 실행할 때는 외부 시스템을 통해 세계와 상호작용한다.
{moduleTerm}`IO.println`은 문자열을 받아 {moduleTerm}`IO` 작업을 반환하는 함수다. 그 작업을 실행하면 주어진 문자열이 표준 출력에 쓰인다.
문자열을 출력하면서 환경에서 따로 읽어 올 정보가 없으므로 {moduleTerm}`IO.println`의 타입은 {moduleTerm}`String → IO Unit`이다.
만약 의미 있는 값을 돌려준다면 {moduleTerm}`IO` 작업의 결과 타입이 {moduleTerm}`Unit`과 다른 타입이라는 데서 그 사실이 드러날 것이다.



# 함수형 프로그래밍과 효과
%%%
tag := "fp-effects"
%%%

Lean의 계산 모형은 수학식의 평가에 바탕을 둔다. 변수마다 값이 딱 하나 정해지고 시간이 지나도 그 값은 바뀌지 않는다.
식을 평가한 결과도 변하지 않는다. 같은 식을 다시 평가하면 언제나 같은 결과가 나온다.

한편 쓸모 있는 프로그램이라면 외부 세계와 상호작용해야 한다.
입력도 출력도 하지 않는 프로그램은 사용자에게 데이터를 요청하거나, 디스크에 파일을 만들거나, 네트워크 연결을 열 수 없다.
Lean은 Lean 자체로 작성했다. 그리고 Lean 컴파일러는 실제로 파일을 읽고 쓰며 텍스트 편집기와 통신한다.
같은 식에서 항상 같은 결과가 나오는 언어로 어떻게 디스크에서 파일을 읽는 프로그램을 작성할 수 있을까? 파일 내용은 시간이 지나면 달라질 수도 있는데 말이다.

부수 효과를 조금 다르게 생각하면 이 모순처럼 보이는 상황을 이해할 수 있다.
커피와 샌드위치를 파는 카페를 상상해 보자.
직원은 둘이다. 한 사람은 주문받은 음식을 준비하는 요리사이고, 다른 한 사람은 카운터에서 손님을 응대하며 주문서를 넣는다.
요리사는 무뚝뚝해서 바깥세상과 접촉하기를 꺼리지만, 이 카페의 자랑인 음식과 음료를 한결같은 솜씨로 만들어 낸다.
다만 그러려면 조용히 집중해야 하므로 누가 말을 걸어서는 안 된다.
카운터 직원은 상냥하지만 요리에는 영 소질이 없다.
손님은 카운터 직원과 이야기하고, 직원은 실제 조리를 모두 요리사에게 맡긴다.
요리사가 손님에게 확인할 일이 있으면, 예를 들어 알레르기가 있는지 물어봐야 하면 카운터 직원에게 쪽지를 보낸다. 직원은 손님에게 물어보고 답을 쪽지에 적어 요리사에게 돌려준다.

이 비유에서 요리사는 Lean 언어다.
주문이 들어오면 요리사는 매번 주문한 그대로 만들어 낸다.
카운터 직원은 외부 세계와 상호작용하는 *런타임 시스템*(run-time system)이다. 결제를 받고, 음식을 내주고, 손님과 대화한다.
두 사람은 각자 잘하는 일을 나누어 맡으면서 함께 카페 운영에 필요한 일을 모두 해낸다.
손님 응대를 맡기고 나면 요리사가 훌륭한 커피와 샌드위치를 만드는 데 집중할 수 있듯이, Lean의 계산에는 부수 효과가 없으므로 형식적인 수학 증명에 프로그램을 활용할 수 있다.
프로그래머도 프로그램의 각 부분을 따로 이해하기 쉽다. 구성 요소들을 은연중에 서로 얽어 놓는 숨은 상태 변화가 없기 때문이다.
요리사의 쪽지는 Lean 식을 평가해 얻은 {moduleTerm}`IO` 작업이고, 카운터 직원의 답장은 효과를 실행한 뒤 돌려주는 값이다.

이 모형은 Lean 언어와 컴파일러, 런타임 시스템(RTS)이 함께 동작하는 실제 방식과 상당히 비슷하다.
C로 작성한 런타임 시스템의 기본 연산들이 모든 기초적인 효과를 구현한다.
프로그램을 실행하면 RTS는 {moduleTerm}`main` 작업을 호출하고, 실행할 새 {moduleTerm}`IO` 작업들을 돌려받는다.
RTS는 이 작업들을 실행하면서 계산은 사용자가 작성한 Lean 코드에 맡긴다.
Lean 내부에서 보면 프로그램에는 부수 효과가 없고 {moduleTerm}`IO` 작업은 수행할 일을 기술한 값일 뿐이다.
프로그램을 사용하는 외부에서 보면 부수 효과를 일으키는 층이 있어 이를 통해 프로그램의 핵심 로직과 상호작용한다.


# 세계를 인수로 받는 함수형 프로그래밍
%%%
tag := "fp-world-passing"
%%%


Lean의 부수 효과를 이해하는 또 다른 방법은 {moduleTerm}`IO` 작업을 세계 전체를 인수로 받아 결과값과 새 세계의 쌍을 반환하는 함수로 보는 것이다.
이렇게 보면 표준 입력에서 한 줄을 읽는 일도 _순수 함수_다. 매번 다른 세계를 인수로 받기 때문이다.
표준 출력에 한 줄을 쓰는 일도 순수 함수다. 함수가 돌려준 세계는 처음에 받은 세계와 다르다.
프로그램은 한 번 쓴 세계를 다시 쓰거나 새 세계를 돌려주는 일을 빠뜨리지 않도록 주의해야 한다. 그러면 시간을 거슬러 올라가거나 세계가 끝나 버리는 셈이니까!
추상화의 경계를 잘 정하면 이런 프로그래밍을 안전하게 할 수 있다.
모든 기본 {moduleTerm}`IO` 작업이 세계 하나를 받아 새 세계 하나를 반환하고 이 규칙을 보존하는 도구로만 작업을 조합할 수 있다면 문제는 생기지 않는다.

이 모형을 그대로 구현할 수는 없다. 우주 전체를 Lean 값으로 바꾸어 메모리에 담을 수는 없는 노릇이다.
하지만 세계를 대신하는 추상적인 토큰을 써서 변형된 모형을 구현할 수 있다.
프로그램이 시작되면 세계를 나타내는 토큰 하나를 받는다.
이 토큰을 기본 입출력 연산에 전달하고, 각 연산이 돌려준 토큰을 다시 다음 단계로 넘긴다.
프로그램이 끝나면 토큰을 운영 체제에 돌려준다.

이 부수 효과 모형을 떠올리면 RTS가 수행할 일을 기술한 {moduleTerm}`IO` 작업을 Lean이 내부적으로 어떻게 표현하는지 잘 이해할 수 있다.
현실 세계를 바꾸는 실제 함수들은 추상화 경계 뒤에 있다.
그런데 실제 프로그램은 대개 효과 하나만 일으키지 않고 여러 효과를 차례로 일으킨다.
Lean에는 여러 효과를 쓸 수 있도록 {kw}`do` 표기법이라는 작은 언어가 있다. 이 표기법으로 기본 {moduleTerm}`IO` 작업을 안전하게 조합해 더 크고 유용한 프로그램을 만들 수 있다.

# {anchorName all}`IO` 작업 조합하기
%%%
tag := "combining-io-actions"
%%%

쓸모 있는 프로그램은 대부분 출력을 내는 일과 함께 입력을 받는 일도 한다. 입력에 따라 결정을 내리기도 하고 입력 데이터를 계산에 사용하기도 한다.
다음 {lit}`HelloName.lean` 프로그램은 사용자에게 이름을 묻고 인사를 건넨다.

```module (anchor:=all)
def main : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout

  stdout.putStrLn "How would you like to be addressed?"
  let input ← stdin.getLine
  let name := input.dropEndWhile Char.isWhitespace

  stdout.putStrLn s!"Hello, {name}!"
```

이 프로그램에서 {anchorName all}`main` 작업은 {kw}`do` 블록으로 이루어진다.
블록에는 _문장_이 차례로 들어간다. 문장은 {kw}`let`으로 지역 변수를 도입하거나 실행할 작업을 지정할 수 있다.
SQL을 데이터베이스와 상호작용하기 위한 전용 언어로 볼 수 있듯이, {kw}`do` 구문은 명령형 프로그램을 표현하기 위한 Lean 안의 작은 전용 언어로 볼 수 있다.
{kw}`do` 블록으로 만든 {anchorName all}`IO` 작업은 각 문장을 순서대로 실행한다.

앞의 프로그램과 같은 방식으로 실행해 보자.

{commandLine}`lean --run HelloName.lean`

사용자가 {lit}`David`라고 답하면 프로그램과 다음과 같이 대화를 주고받는다.

```interaction helloName "hello-name" -showCommand
{ command := "lean", args := #["--run", "HelloName.lean"],
  script := #[
    .expect "How would you like to be addressed?",
    .send "David",
    .expect "Hello, David!",
    .exitCode 0] }
---
< How would you like to be addressed?
> David
< Hello, David!
```

타입 시그니처를 적은 줄은 {lit}`Hello.lean`의 것과 거의 같다.
```module (anchor:=sig)
def main : IO Unit := do
```
차이는 끝에 일련의 명령을 여는 키워드 {moduleTerm}`do`가 있다는 점이다.
{kw}`do` 다음에서 들여쓴 각 줄은 같은 명령 시퀀스에 속한다.

처음 두 줄을 보자.
```module (anchor:=setup)
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
```

이 두 줄은 라이브러리 작업 {moduleTerm (anchor := setup)}`IO.getStdin`과 {moduleTerm (anchor := setup)}`IO.getStdout`을 실행해 각각 {moduleTerm (anchor := setup)}`stdin`과 {moduleTerm (anchor := setup)}`stdout` 핸들을 얻는다.
{moduleTerm}`do` 블록에서 {moduleTerm}`let`은 일반 식에서와 의미가 조금 다르다.
일반 식에서 {moduleTerm}`let`으로 정의한 이름은 지역 정의 바로 다음에 오는 식 하나에서만 쓸 수 있다.
반면 {moduleTerm}`do` 블록에서 {moduleTerm}`let`으로 도입한 지역 바인딩은 다음 문장뿐 아니라 해당 {moduleTerm}`do` 블록의 남은 모든 문장에서 쓸 수 있다.
또 {moduleTerm}`let`은 보통 {lit}`:=`로 이름과 그 정의를 연결하지만, {moduleTerm}`do` 블록 안의 {moduleTerm}`let` 바인딩에는 왼쪽 화살표({lit}`←` 또는 {lit}`<-`)를 쓸 때도 있다.
화살표는 오른쪽 식의 값이 실행할 {moduleTerm}`IO` 작업이라는 뜻이다. 그 작업을 실행한 결과를 지역 변수에 저장한다.
즉 화살표 오른쪽 식의 타입이 {moduleTerm}`IO α`이면, 나머지 {moduleTerm}`do` 블록에서 그 변수의 타입은 {moduleTerm}`α`이다.
{moduleTerm (anchor := setup)}`IO.getStdin`과 {moduleTerm (anchor := setup)}`IO.getStdout`가 {moduleTerm (anchor := sig)}`IO` 작업인 덕분에 프로그램 안에서 필요에 따라 {moduleTerm (anchor := setup)}`stdin`과 {moduleTerm (anchor := setup)}`stdout`를 지역적으로 바꾸어 쓸 수 있어 편리하다.
C에서처럼 전역 변수라면 이런 방식으로 재지정할 수 없지만, {moduleName}`IO` 작업은 실행할 때마다 다른 값을 반환할 수 있다.

{moduleTerm}`do` 블록에서 다음 부분은 사용자에게 이름을 묻는다.

```module (anchor:=question)
  stdout.putStrLn "How would you like to be addressed?"
  let input ← stdin.getLine
  let name := input.dropEndWhile Char.isWhitespace
```

첫 줄은 {moduleTerm (anchor := setup)}`stdout`에 질문을 쓰고, 둘째 줄은 {moduleTerm (anchor := setup)}`stdin`에서 입력을 읽고, 셋째 줄은 입력한 줄 끝에 붙은 줄바꿈 문자와 그 밖의 공백 문자를 제거한다.
{moduleTerm (anchor := question)}`name`의 정의에서 {lit}`←` 대신 {lit}`:=`를 쓴 이유는 {moduleTerm}`String.dropEndWhile`가 {moduleTerm (anchor := sig)}`IO` 작업이 아니라 문자열에 적용하는 일반 함수이기 때문이다.

마지막 줄은 다음과 같다.
```module (anchor:=answer)
  stdout.putStrLn s!"Hello, {name}!"
```

{ref "string-interpolation"}[문자열 보간]으로 사용자가 입력한 이름을 인사말에 넣고 그 결과를 {moduleTerm (anchor := setup)}`stdout`에 쓴다.
