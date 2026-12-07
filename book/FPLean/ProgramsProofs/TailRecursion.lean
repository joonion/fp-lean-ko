module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.ProgramsProofs.TCO"

#doc (Manual) "꼬리 재귀" =>
%%%
tag := "tail-recursion"
file := "Tail-Recursion"
%%%

Lean의 {kw}`do` 표기법에서는 {kw}`for`와 {kw}`while`처럼 익숙한 반복문을 쓸 수 있다. 내부에서는 이런 구문을 재귀 함수 호출로 변환한다. 대부분의 프로그래밍 언어에서 재귀 함수는 반복문에 비해 한 가지 큰 단점이 있다. 반복문은 반복 횟수가 늘어도 스택 공간을 더 쓰지 않지만, 재귀 함수는 재귀 호출 횟수에 비례하는 스택 공간을 쓴다. 보통 스택 공간에는 한계가 있다. 그래서 재귀 함수로 표현하는 것이 자연스러운 알고리즘도 반복문으로 다시 작성하고, 힙에 가변 스택을 따로 할당해 직접 관리해야 할 때가 많다.

함수형 프로그래밍에서는 대개 그 반대다. 상태를 변경하는 반복문으로 자연스럽게 표현한 프로그램이 스택 공간을 소모하는 반면, 재귀 함수로 다시 작성하면 빠르게 실행되기도 한다. 함수형 언어의 중요한 특징인 _꼬리 호출 제거_(tail-call elimination) 덕분이다. 꼬리 호출은 새 스택 프레임을 쌓지 않고 현재 프레임을 교체하는 단순한 점프 명령으로 컴파일할 수 있는 함수 호출이다. 이렇게 호출을 점프로 바꾸는 과정을 꼬리 호출 제거라고 한다.

꼬리 호출 제거는 해도 그만인 최적화가 아니다. 효율적인 함수형 코드를 작성하는 데 꼭 필요한 기능이다. 이 기능을 활용하려면 프로그래머가 어떤 호출이 꼬리 호출인지 확실히 알아볼 수 있어야 하고, 컴파일러가 그 호출을 제거해 준다는 것도 믿을 수 있어야 한다.

{anchorName NonTailSum}`NonTail.sum`은 {anchorName NonTailSum}`Nat` 값으로 이루어진 리스트의 합을 구한다.

```anchor NonTailSum
def NonTail.sum : List Nat → Nat
  | [] => 0
  | x :: xs => x + sum xs
```
리스트 {anchorTerm NonTailSumOneTwoThree}`[1, 2, 3]`에 이 함수를 적용하면 다음 순서로 평가된다.
```anchorEvalSteps NonTailSumOneTwoThree
NonTail.sum [1, 2, 3]
===>
1 + (NonTail.sum [2, 3])
===>
1 + (2 + (NonTail.sum [3]))
===>
1 + (2 + (3 + (NonTail.sum [])))
===>
1 + (2 + (3 + 0))
===>
1 + (2 + 3)
===>
1 + 5
===>
6
```
각 단계에서 괄호는 {anchorName NonTailSumOneTwoThree}`NonTail.sum`의 재귀 호출을 나타낸다. 세 수를 더하려면 먼저 리스트가 비어 있지 않은지 확인한다. 리스트의 머리인 {anchorTerm NonTailSumOneTwoThree}`1`을 꼬리의 합에 더하려면 먼저 꼬리의 합을 계산해야 한다.
```anchorEvalStep NonTailSumOneTwoThree 1
1 + (NonTail.sum [2, 3])
```
꼬리의 합을 계산하려면 이번에도 리스트가 비었는지 확인해야 한다. 꼬리는 비어 있지 않고, 그 머리는 {anchorTerm NonTailSumOneTwoThree}`2`다. 이제 다음 식은 {anchorTerm NonTailSumOneTwoThree}`NonTail.sum [3]`이 결과를 돌려주기를 기다린다.
```anchorEvalStep NonTailSumOneTwoThree 2
1 + (2 + (NonTail.sum [3]))
```
런타임 호출 스택은 바로 이런 일을 한다. {anchorTerm NonTailSumOneTwoThree}`1`, {anchorTerm NonTailSumOneTwoThree}`2`, {anchorTerm NonTailSumOneTwoThree}`3`라는 값과 각 값을 재귀 호출의 결과에 더해야 한다는 사실을 기억한다. 재귀 호출이 하나씩 끝날 때마다 그 호출을 수행한 스택 프레임으로 제어가 돌아가고, 거기서 덧셈이 한 번씩 이루어진다. 리스트의 머리와 남은 덧셈을 기억하려면 리스트 길이에 비례하는 공간이 필요하다.

{anchorName TailSum}`Tail.sum` 역시 {anchorName TailSum}`Nat` 값으로 이루어진 리스트의 합을 구한다.

```anchor TailSum
def Tail.sumHelper (soFar : Nat) : List Nat → Nat
  | [] => soFar
  | x :: xs => sumHelper (x + soFar) xs

def Tail.sum (xs : List Nat) : Nat :=
  Tail.sumHelper 0 xs
```
리스트 {anchorTerm TailSumOneTwoThree}`[1, 2, 3]`에 적용하면 다음 순서로 평가된다.
```anchorEvalSteps TailSumOneTwoThree
Tail.sum [1, 2, 3]
===>
Tail.sumHelper 0 [1, 2, 3]
===>
Tail.sumHelper (0 + 1) [2, 3]
===>
Tail.sumHelper 1 [2, 3]
===>
Tail.sumHelper (1 + 2) [3]
===>
Tail.sumHelper 3 [3]
===>
Tail.sumHelper (3 + 3) []
===>
Tail.sumHelper 6 []
===>
6
```
내부의 보조 함수도 자신을 재귀 호출한다. 하지만 최종 결과를 계산하기 위해 호출 지점에 따로 기억해 둘 것이 없다. {anchorName TailSum}`Tail.sumHelper`가 기저 사례에 도달하면 곧바로 {anchorName TailSum}`Tail.sum`으로 돌아가도 된다. 중간에 호출된 {anchorName TailSum}`Tail.sumHelper`는 재귀 호출의 결과를 그대로 돌려주기 때문이다. 따라서 {anchorName TailSum}`Tail.sumHelper`를 재귀 호출할 때마다 같은 스택 프레임을 다시 쓸 수 있다. 바로 이런 프레임 재사용이 꼬리 호출 제거다. {anchorName TailSum}`Tail.sumHelper` 같은 함수를 _꼬리 재귀 함수_라고 한다.

{anchorName TailSum}`Tail.sumHelper`의 첫 번째 인수에는 원래 호출 스택에 기억해 두어야 했던 정보가 모두 들어 있다. 바로 지금까지 읽은 수들의 합이다. 재귀 호출을 할 때마다 호출 스택에 새 정보를 쌓는 대신 이 인수의 값을 갱신한다. {anchorName TailSum}`soFar`처럼 호출 스택에 쌓일 정보를 담아 전달하는 인수를 _누산기_(accumulator)라고 한다.

원서를 집필할 당시 저자의 컴퓨터에서 {anchorName NonTailSum}`NonTail.sum`은 원소가 216,856개 이상인 리스트를 전달하면 스택 오버플로로 실행이 중단되었다. 반면 {anchorName TailSum}`Tail.sum`은 원소 100,000,000개의 합도 스택 오버플로 없이 구했다. {anchorName TailSum}`Tail.sum`을 실행하는 동안 새 스택 프레임을 쌓을 필요가 없기 때문에, 현재 리스트를 가변 변수에 저장하는 {kw}`while` 반복문과 완전히 동등하다. 재귀 호출 때마다 스택에 있는 함수 인수를 리스트의 다음 노드로 바꾸기만 하면 된다.


# 꼬리 위치와 꼬리 위치가 아닌 곳
%%%
tag := "tail-positions"
%%%

{anchorName TailSum}`Tail.sumHelper`가 꼬리 재귀 함수인 이유는 재귀 호출이 _꼬리 위치_(tail position)에 있기 때문이다. 쉽게 말해, 호출한 쪽에서 반환값을 손대지 않고 곧바로 돌려줄 수 있다면 그 호출은 꼬리 위치에 있다. 식의 구조를 살펴보면 꼬리 위치를 더 엄밀하게 정의할 수 있다.

{kw}`match` 식이 꼬리 위치에 있으면 각 분기도 꼬리 위치에 있다. {kw}`match`가 어느 분기를 선택하면 그 분기로 곧바로 제어가 넘어가기 때문이다. 마찬가지로 {kw}`if` 식이 꼬리 위치에 있으면 {kw}`if`의 두 분기도 꼬리 위치에 있다. 끝으로 {kw}`let` 식이 꼬리 위치에 있으면 그 본문도 꼬리 위치에 있다.

나머지 위치는 모두 꼬리 위치가 아니다. 함수나 생성자의 인수를 평가할 때는 그 값에 어떤 함수나 생성자를 적용할지 기억해야 하므로 인수는 꼬리 위치에 있지 않다. 내부 함수의 본문 역시 꼬리 위치에 있지 않다. 함수 본문은 호출을 받아야 평가되므로 제어가 그곳으로 넘어간다는 보장조차 없다. 함수 타입의 본문도 마찬가지다. {lit}`(x : α) → E`에서 {lit}`E`를 평가할 때는 결과 타입을 {lit}`(x : α) → ...`로 감싸야 한다는 사실을 기억해야 한다.

{anchorName NonTailSum}`NonTail.sum`에서 재귀 호출은 {anchorTerm NonTailSum}`+`의 인수이므로 꼬리 위치에 있지 않다. {anchorName TailSum}`Tail.sumHelper`에서는 패턴 매칭이 곧 함수 본문이고 재귀 호출은 그 분기에 곧바로 나타나므로 꼬리 위치에 있다.

원서를 집필할 당시 Lean은 재귀 함수가 자기 자신을 직접 꼬리 호출할 때만 그 호출을 제거했다. 즉 {lit}`f`의 정의에서 {lit}`f`를 꼬리 호출하면 제거되지만, 다른 함수 {lit}`g`를 꼬리 호출하면 제거되지 않는다. 다른 함수로의 꼬리 호출도 제거해서 스택 프레임을 아낄 수는 있지만, 당시 Lean에는 구현되어 있지 않았다.

# 리스트 뒤집기
%%%
tag := "reversing-lists-tail-recursively"
%%%

{anchorName NonTailReverse}`NonTail.reverse`는 각 부분 리스트의 머리를 재귀 호출 결과의 끝에 붙여 리스트를 뒤집는다.

```anchor NonTailReverse
def NonTail.reverse : List α → List α
  | [] => []
  | x :: xs => reverse xs ++ [x]
```
이 함수로 {anchorTerm NonTailReverseSteps}`[1, 2, 3]`을 뒤집으면 다음 단계를 거친다.
```anchorEvalSteps NonTailReverseSteps
NonTail.reverse [1, 2, 3]
===>
(NonTail.reverse [2, 3]) ++ [1]
===>
((NonTail.reverse [3]) ++ [2]) ++ [1]
===>
(((NonTail.reverse []) ++ [3]) ++ [2]) ++ [1]
===>
(([] ++ [3]) ++ [2]) ++ [1]
===>
([3] ++ [2]) ++ [1]
===>
[3, 2] ++ [1]
===>
[3, 2, 1]
```

꼬리 재귀 버전에서는 매 단계에서 누산기에 {lit}`· ++ [x]` 대신 {lit}`x :: ·`를 적용한다.

```anchor TailReverse
def Tail.reverseHelper (soFar : List α) : List α → List α
  | [] => soFar
  | x :: xs => reverseHelper (x :: soFar) xs

def Tail.reverse (xs : List α) : List α :=
  Tail.reverseHelper [] xs
```
{anchorName NonTailReverse}`NonTail.reverse`에서는 각 스택 프레임에 기억해 둔 연산을 기저 사례에 도달한 뒤부터 적용하기 때문이다. 마지막에 기억한 연산이 가장 먼저 실행되는 후입선출 순서다. 반면 누산기를 전달하는 버전에서는 원래의 기저 사례에 이르기 전, 리스트의 첫 원소부터 누산기를 갱신한다. 다음 축약 단계를 보면 그 차이를 알 수 있다.
```anchorEvalSteps TailReverseSteps
Tail.reverse [1, 2, 3]
===>
Tail.reverseHelper [] [1, 2, 3]
===>
Tail.reverseHelper [1] [2, 3]
===>
Tail.reverseHelper [2, 1] [3]
===>
Tail.reverseHelper [3, 2, 1] []
===>
[3, 2, 1]
```
꼬리 재귀를 쓰지 않는 버전은 기저 사례에서 시작해 리스트의 오른쪽에서 왼쪽으로 돌아오며 재귀 호출의 결과를 수정한다. 누산기를 쓰면 리스트에서 먼저 만난 원소가 누산기에 먼저 반영되는 선입선출 순서다. 꼬리 재귀 버전은 리스트의 머리에서 시작해 왼쪽에서 오른쪽으로 진행하면서 누산기의 초깃값을 차례로 바꾼다.

덧셈에는 교환 법칙이 성립하므로 {anchorName TailSum}`Tail.sum`에서는 처리 순서가 달라져도 따로 신경 쓸 필요가 없었다. 하지만 리스트 이어 붙이기에는 교환 법칙이 성립하지 않는다. 따라서 반대 방향으로 진행하면서도 같은 효과를 내는 연산을 찾아야 한다. {anchorName NonTailReverse}`NonTail.reverse`에서 재귀 호출 결과의 뒤에 {anchorTerm NonTailReverse}`[x]`를 붙이는 일은, 반대 순서로 결과를 만들 때 리스트의 앞에 {anchorName NonTailReverse}`x`를 추가하는 일에 대응한다.

# 재귀 호출이 여러 개인 경우
%%%
tag := "multiple-call-tail-recursion"
%%%

{anchorName mirrorNew (module := Examples.Monads.Conveniences)}`BinTree.mirror`의 정의에는 재귀 호출이 두 개 있다.

```anchor mirrorNew (module := Examples.Monads.Conveniences)
def BinTree.mirror : BinTree α → BinTree α
  | .leaf => .leaf
  | .branch l x r => .branch (mirror r) x (mirror l)
```
명령형 언어에서는 보통 {anchorName NonTailReverse}`reverse`나 {anchorName NonTailSum}`sum` 같은 함수에 while 반복문을 쓰지만, 트리를 이런 식으로 순회할 때는 재귀 함수를 쓴다. 적어도 이 책에서 소개한 기법만으로는 이 함수를 누산기 전달 방식의 꼬리 재귀 함수로 간단히 옮길 수 없다.

재귀 단계마다 재귀 호출이 여러 번 필요하면 대개 누산기 전달 방식을 쓰기 어렵다. 재귀 함수를 반복문과 명시적인 자료구조로 다시 작성할 때와 비슷한 어려움이 따르는 데다, 함수가 종료한다는 사실을 Lean에 납득시켜야 한다. 다만 {anchorName mirrorNew (module:=Examples.Monads.Conveniences)}`BinTree.mirror`에서 보듯 재귀 호출이 여러 번 나타난다면 흔히 자료구조의 생성자에 그 자료구조 자체가 여러 번 재귀적으로 등장한다. 이런 구조는 흔히 전체 크기에 비해 깊이가 로그 규모여서 스택과 힙 중 어느 쪽을 사용할지에 따른 차이도 덜 크다. _연속 전달 스타일_(continuation-passing style)이나 _탈함수화_(defunctionalization)처럼 이런 함수를 꼬리 재귀로 바꾸는 체계적인 기법도 있지만, 이 책의 범위를 벗어난다.

# 연습문제
%%%
tag := "tail-recursion-exercises"
%%%

다음 함수들은 꼬리 재귀를 사용하지 않는다. 각각을 누산기를 전달하는 꼬리 재귀 함수로 바꾸어라.


```anchor NonTailLength
def NonTail.length : List α → Nat
  | [] => 0
  | _ :: xs => NonTail.length xs + 1
```


```anchor NonTailFact
def NonTail.factorial : Nat → Nat
  | 0 => 1
  | n + 1 => factorial n * (n + 1)
```

{anchorName NonTailFilter}`NonTail.filter`를 바꾼 프로그램은 꼬리 재귀 덕분에 일정한 크기의 스택 공간을 사용해야 하며, 실행 시간은 입력 리스트의 길이에 비례해야 한다. 원래 함수에 비해 상수 배의 비용이 더 드는 것은 괜찮다.

```anchor NonTailFilter
def NonTail.filter (p : α → Bool) : List α → List α
  | [] => []
  | x :: xs =>
    if p x then
      x :: filter p xs
    else
      filter p xs
```
