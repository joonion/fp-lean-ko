module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.DependentTypes"

#doc (Manual) "인덱스를 갖는 타입족" =>
%%%
tag := "indexed-families"
file := "Indexed-Families"
%%%

다형 귀납적 타입은 타입을 인수로 받는다. 예를 들어 {moduleName}`List`는 리스트 원소의 타입을 정하는 인수를 받고, {moduleName}`Except`는 예외와 결과값의 타입을 정하는 인수를 받는다. 데이터 타입의 모든 생성자에서 동일하게 유지되는 이런 타입 인수를 _매개변수_라고 한다.

하지만 귀납적 타입에 넘기는 인수가 모든 생성자에서 같아야 하는 것은 아니다. 어떤 생성자를 선택하느냐에 따라 타입에 넘기는 인수가 달라지는 귀납적 타입을 *인덱스를 갖는 타입족*(indexed family)이라고 하고, 달라지는 인수를 _인덱스_라고 한다. 이런 타입족의 ‘Hello, World!’ 격인 예제로, 원소의 타입에 더해 리스트의 길이까지 타입에 담은 리스트가 있다. 관례상 이를 ‘벡터’라고 한다.

```anchor Vect
inductive Vect (α : Type u) : Nat → Type u where
   | nil : Vect α 0
   | cons : α → Vect α n → Vect α (n + 1)
```

{anchorName vect3}`String` 값 세 개로 이루어진 벡터에는 {anchorName vect3}`String` 값이 세 개 들어 있다는 사실이 타입에 드러난다.

```anchor vect3
example : Vect String 3 :=
  .cons "one" (.cons "two" (.cons "three" .nil))
```


함수를 선언할 때 콜론 앞에 적은 인수는 정의 전체에서 쓸 수 있다. 콜론 뒤에 인수를 두면 그 인수에 패턴 매칭해 경우별로 함수를 정의할 수 있다. 귀납적 데이터 타입에도 비슷한 원리가 적용된다. 선언 첫 줄의 콜론 앞에서 이름을 붙인 인수 {anchorName Vect}`α`는 매개변수다. 따라서 정의 안에서 {anchorName Vect}`Vect`가 나올 때마다 첫 번째 인수로 같은 값을 넘겨야 한다. 반면 {anchorName Vect}`Nat` 인수는 콜론 뒤에 있으므로 값이 달라질 수 있는 인덱스다. 실제로 {anchorName Vect}`nil`과 {anchorName Vect}`cons`의 생성자 선언에서 {anchorName Vect}`Vect`는 세 번 나오는데, 첫 번째 인수는 언제나 {anchorName Vect}`α`이고 두 번째 인수는 세 곳에서 각각 다르다.



{anchorName Vect}`nil` 선언을 보면 이 생성자의 타입은 {anchorTerm Vect}`Vect α 0`이다. 따라서 {anchorTerm nilNotLengthThree}`Vect String 3`을 기대하는 문맥에서 {anchorName nilNotLengthThree}`Vect.nil`을 쓰면 타입 오류가 난다. {anchorTerm otherEx}`List String`을 기대하는 문맥에서 {anchorTerm otherEx}`[1, 2, 3]`를 쓰면 타입 오류가 나는 것과 같다.
```anchor nilNotLengthThree
example : Vect String 3 := Vect.nil
```
```anchorError nilNotLengthThree
Type mismatch
  Vect.nil
has type
  Vect ?m.3 0
but is expected to have type
  Vect String 3
```
이 예에서 {anchorTerm Vect}`0`과 {anchorTerm nilNotLengthThree}`3`이 일치하지 않는 것은 다른 타입 불일치와 똑같은 역할을 한다. {anchorTerm Vect}`0`과 {anchorTerm nilNotLengthThree}`3`은 그 자체로는 타입이 아닌데도 그렇다. 메시지에 나온 메타변수는 {anchorName otherEx}`Vect.nil`의 원소 타입이 무엇이든 될 수 있다는 뜻이므로 여기서는 신경 쓰지 않아도 된다.

이런 타입을 _타입족_이라고 부르는 까닭은 인덱스 값에 따라 쓸 수 있는 생성자가 달라지기 때문이다. 어떤 의미에서는 인덱스를 갖는 타입족이 하나의 타입이라기보다는 서로 연관된 타입의 모음이고, 인덱스 값을 고르는 것이 곧 모음에서 타입 하나를 고르는 일이다. {anchorName Vect}`Vect`의 인덱스로 {anchorTerm otherEx}`5`를 고르면 {anchorName Vect}`cons` 생성자만 쓸 수 있고 {anchorTerm Vect}`0`을 고르면 {anchorName Vect}`nil`만 쓸 수 있다.

인덱스가 아직 정해지지 않았으면(예를 들어 변수이면) 값이 정해질 때까지 어느 생성자도 쓸 수 없다. 길이를 {anchorName nilNotLengthN}`n`으로 두면 {anchorName otherEx}`Vect.nil`도 {anchorName consNotLengthN}`Vect.cons`도 쓸 수 없다. 변수 {anchorName nilNotLengthN}`n`이 나타내는 {anchorName Vect}`Nat` 값이 {anchorTerm Vect}`0`과 일치할지, {anchorTerm Vect}`n + 1`과 일치할지 알 수 없기 때문이다.
```anchor nilNotLengthN
example : Vect String n := Vect.nil
```
```anchorError nilNotLengthN
Type mismatch
  Vect.nil
has type
  Vect ?m.2 0
but is expected to have type
  Vect String n
```
```anchor consNotLengthN
example : Vect String n := Vect.cons "Hello" (Vect.cons "world" Vect.nil)
```
```anchorError consNotLengthN
Type mismatch
  Vect.cons "Hello" (Vect.cons "world" Vect.nil)
has type
  Vect String (0 + 1 + 1)
but is expected to have type
  Vect String n
```

리스트 길이가 타입의 일부가 되면 타입이 더 많은 정보를 알려 준다. 예를 들어 {anchorName replicateStart}`Vect.replicate`은 주어진 값을 여러 번 복제해 {anchorName replicateStart}`Vect`를 만드는 함수다. 그 뜻을 정확히 담은 타입은 다음과 같다.
```anchor replicateStart
def Vect.replicate (n : Nat) (x : α) : Vect α n := _
```
인수 {anchorName replicateStart}`n`이 결과의 길이 자리에 나타난다. 밑줄 자리표시자의 메시지를 보면 그 자리에 무엇을 작성해야 하는지 알 수 있다.
```anchorError replicateStart
don't know how to synthesize placeholder
context:
α : Type u_1
n : Nat
x : α
⊢ Vect α n
```

인덱스를 갖는 타입족에서는 생성자의 인덱스와 기대 타입의 인덱스가 일치한다고 Lean이 판단할 수 있을 때만 생성자를 적용할 수 있다. 그런데 두 생성자 중 어느 쪽도 인덱스가 {anchorName replicateStart}`n`과 일치하지 않는다. {anchorName Vect}`nil`은 {anchorName otherEx}`Nat.zero`와, {anchorName Vect}`cons`는 {anchorName otherEx}`Nat.succ`와 일치한다. 앞의 타입 오류 예제와 마찬가지로 변수 {anchorName Vect}`n`은 함수에 인수로 넘긴 {anchorName Vect}`Nat` 값에 따라 어느 쪽이든 될 수 있다. 해결 방법은 패턴 매칭으로 두 경우를 나누어 보는 것이다.
```anchor replicateMatchOne
def Vect.replicate (n : Nat) (x : α) : Vect α n :=
  match n with
  | 0 => _
  | k + 1 => _
```
기대 타입에 {anchorName replicateStart}`n`이 있으므로 {anchorName replicateStart}`n`에 패턴 매칭하면 두 분기에서 기대 타입이 각각 _구체화된다_. 첫 번째 밑줄에서 기대 타입은 {lit}`Vect α 0`가 되었다.
```anchorError replicateMatchOne
don't know how to synthesize placeholder
context:
α : Type u_1
n : Nat
x : α
⊢ Vect α 0
```
두 번째 밑줄에서는 {lit}`Vect α (k + 1)`가 되었다.
```anchorError replicateMatchTwo
don't know how to synthesize placeholder
context:
α : Type u_1
n : Nat
x : α
k : Nat
⊢ Vect α (k + 1)
```
이처럼 패턴 매칭으로 값의 구조를 알아내는 동시에 프로그램의 타입까지 구체화하는 것을 *의존적 패턴 매칭*(dependent pattern matching)이라고 한다.

타입이 구체화되었으므로 이제 생성자를 적용할 수 있다. 첫 번째 밑줄에는 {anchorName otherEx}`Vect.nil`이, 두 번째 밑줄에는 {anchorName consNotLengthN}`Vect.cons`가 맞는다.
```anchor replicateMatchFour
def Vect.replicate (n : Nat) (x : α) : Vect α n :=
  match n with
  | 0 => .nil
  | k + 1 => .cons _ _
```
{anchorName replicateMatchFour}`.cons` 아래의 첫 번째 밑줄에는 {anchorName replicateMatchFour}`α` 타입의 값이 필요하다. 사용할 수 있는 {anchorName replicateMatchFour}`α` 타입의 값으로 {anchorName replicateMatchFour}`x`가 있다.
```anchorError replicateMatchFour
don't know how to synthesize placeholder
context:
α : Type u_1
n : Nat
x : α
k : Nat
⊢ α
```
두 번째 밑줄에는 {lit}`Vect α k`가 필요하다. {anchorName replicate}`replicate`를 재귀 호출하면 이 값을 얻을 수 있다.
```anchorError replicateMatchFive
don't know how to synthesize placeholder
context:
α : Type u_1
n : Nat
x : α
k : Nat
⊢ Vect α k
```
이렇게 완성한 {anchorName replicate}`replicate`의 정의는 다음과 같다.

```anchor replicate
def Vect.replicate (n : Nat) (x : α) : Vect α n :=
  match n with
  | 0 => .nil
  | k + 1 => .cons x (replicate k x)
```

{anchorName replicate}`Vect.replicate`의 타입에 담긴 정보는 함수를 작성할 때만 도움이 되는 것이 아니다. 호출하는 쪽에서도 소스 코드를 읽기 전에 예상치 못한 몇몇 구현을 배제할 수 있다. 예를 들어 보통 리스트를 쓰는 {anchorName listReplicate}`replicate` 함수는 길이가 잘못된 리스트를 만들 수도 있다.

```anchor listReplicate
def List.replicate (n : Nat) (x : α) : List α :=
  match n with
  | 0 => []
  | k + 1 => x :: x :: replicate k x
```
그러나 {anchorName replicateOops}`Vect.replicate`에서 같은 실수를 하면 타입 오류가 난다.
```anchor replicateOops
def Vect.replicate (n : Nat) (x : α) : Vect α n :=
  match n with
  | 0 => .nil
  | k + 1 => .cons x (.cons x (replicate k x))
```
```anchorError replicateOops
Application type mismatch: The argument
  cons x (replicate k x)
has type
  Vect α (k + 1)
but is expected to have type
  Vect α k
in the application
  cons x (cons x (replicate k x))
```


{anchorName otherEx}`List.zip`은 첫 번째 리스트의 첫 원소와 두 번째 리스트의 첫 원소를 쌍으로 묶고, 양쪽의 두 번째 원소를 쌍으로 묶는 식으로 두 리스트를 결합한다. 예를 들어 {anchorName otherEx}`List.zip`으로 미국 오리건주에서 가장 높은 봉우리 세 곳과 덴마크에서 가장 높은 봉우리 세 곳을 짝지을 수 있다.
```anchorTerm zip1
["Mount Hood",
 "Mount Jefferson",
 "South Sister"].zip ["Møllehøj", "Yding Skovhøj", "Ejer Bavnehøj"]
```
결과는 쌍 세 개로 이루어진 리스트다.
```anchorTerm zip1
[("Mount Hood", "Møllehøj"),
 ("Mount Jefferson", "Yding Skovhøj"),
 ("South Sister", "Ejer Bavnehøj")]
```
두 리스트의 길이가 다를 때는 어떻게 해야 할지 조금 모호하다. 다른 여러 언어에서처럼 Lean은 긴 쪽에 남는 원소를 무시한다. 예를 들어 오리건에서 가장 높은 봉우리 다섯 곳의 높이와 덴마크에서 가장 높은 봉우리 세 곳의 높이를 결합하면 쌍이 세 개만 나온다. 다음 식을
```anchorTerm zip2
[3428.8, 3201, 3158.5, 3075, 3064].zip [170.86, 170.77, 170.35]
```
평가한 결과는 다음과 같다.
```anchorTerm zip2
[(3428.8, 170.86), (3201, 170.77), (3158.5, 170.35)]
```

이 방식은 언제나 답을 돌려주므로 편리하지만, 의도치 않게 리스트의 길이가 다를 때 데이터 일부를 버릴 위험이 있다. F#에서 {fsharp}`List.zip`은 길이가 일치하지 않으면 예외를 던진다. 다음 {lit}`fsi` 세션에서 확인할 수 있다.
```fsharp
> List.zip [3428.8; 3201.0; 3158.5; 3075.0; 3064.0] [170.86; 170.77; 170.35];;
```
```fsharpError
System.ArgumentException: The lists had different lengths.
list2 is 2 elements shorter than list1 (Parameter 'list2')
   at Microsoft.FSharp.Core.DetailedExceptions.invalidArgDifferentListLength[?](String arg1, String arg2, Int32 diff) in /builddir/build/BUILD/dotnet-v3.1.424-SDK/src/fsharp.3ef6f0b514198c0bfa6c2c09fefe41a740b024d5/src/fsharp/FSharp.Core/local.fs:line 24
   at Microsoft.FSharp.Primitives.Basics.List.zipToFreshConsTail[a,b](FSharpList`1 cons, FSharpList`1 xs1, FSharpList`1 xs2) in /builddir/build/BUILD/dotnet-v3.1.424-SDK/src/fsharp.3ef6f0b514198c0bfa6c2c09fefe41a740b024d5/src/fsharp/FSharp.Core/local.fs:line 918
   at Microsoft.FSharp.Primitives.Basics.List.zip[T1,T2](FSharpList`1 xs1, FSharpList`1 xs2) in /builddir/build/BUILD/dotnet-v3.1.424-SDK/src/fsharp.3ef6f0b514198c0bfa6c2c09fefe41a740b024d5/src/fsharp/FSharp.Core/local.fs:line 929
   at Microsoft.FSharp.Collections.ListModule.Zip[T1,T2](FSharpList`1 list1, FSharpList`1 list2) in /builddir/build/BUILD/dotnet-v3.1.424-SDK/src/fsharp.3ef6f0b514198c0bfa6c2c09fefe41a740b024d5/src/fsharp/FSharp.Core/list.fs:line 466
   at <StartupCode$FSI_0006>.$FSI_0006.main@()
Stopped due to error
```
이렇게 하면 실수로 정보를 버리지는 않지만 프로그램이 비정상 종료되는 것도 문제다. Lean에서 이에 해당하는 방식을 택하면 {anchorName otherEx}`Option`이나 {anchorName otherEx}`Except` 모나드를 써야 한다. 그만한 안전성을 얻는 데 비해 부담이 클 수 있다.

:::paragraph
반면 {anchorName Vect}`Vect`를 쓰면 두 인수의 길이가 같아야 한다는 조건을 타입에 담아 {anchorName VectZip}`zip`을 작성할 수 있다.

```anchor VectZip
def Vect.zip : Vect α n → Vect β n → Vect (α × β) n
  | .nil, .nil => .nil
  | .cons x xs, .cons y ys => .cons (x, y) (zip xs ys)
```

이 정의에는 두 인수가 모두 {anchorName otherEx}`Vect.nil`인 경우와 모두 {anchorName consNotLengthN}`Vect.cons`인 경우만 있다. 그런데도 Lean은 정의를 받아들인다. {anchorName otherEx}`List`에 대해 비슷한 정의를 작성할 때처럼 빠진 경우가 있다는 오류가 생기지 않는다.
```anchor zipMissing
def List.zip : List α → List β → List (α × β)
  | [], [] => []
  | x :: xs, y :: ys => (x, y) :: zip xs ys
```
```anchorError zipMissing
Missing cases:
[], (List.cons _ _)
(List.cons _ _), []
```
:::

첫 번째 패턴의 생성자 {anchorName Vect}`nil`이나 {anchorName Vect}`cons`가 길이 {anchorName VectZip}`n`에 대해 타입 검사기가 아는 내용을 _구체화하기_ 때문이다. 첫 번째 패턴이 {anchorName Vect}`nil`이면 길이는 {anchorTerm VectZipLen}`0`이므로 두 번째 패턴은 {anchorName Vect}`nil`뿐이다. 마찬가지로 첫 번째 패턴이 {anchorName Vect}`cons`이면 어떤 {anchorName VectZipLen}`Nat` 값 {anchorName VectZipLen}`k`에 대해 길이가 {anchorTerm VectZipLen}`k+1`임을 알 수 있으므로 두 번째 패턴으로 가능한 것은 {anchorName Vect}`cons`뿐이다. 실제로 {anchorName Vect}`nil`과 {anchorName Vect}`cons`를 함께 쓰는 경우를 추가하면 길이가 맞지 않아 타입 오류가 난다.
```anchor zipExtraCons
def Vect.zip : Vect α n → Vect β n → Vect (α × β) n
  | .nil, .nil => .nil
  | .nil, .cons y ys => .nil
  | .cons x xs, .cons y ys => .cons (x, y) (zip xs ys)
```
```anchorError zipExtraCons
Type mismatch
  Vect.cons y ys
has type
  Vect ?m.10 (?m.16 + 1)
but is expected to have type
  Vect β 0
```
{anchorName VectZipLen}`n`을 명시적 인수로 바꾸면 길이가 구체화되는 모습을 확인할 수 있다.

```anchor VectZipLen
def Vect.zip : (n : Nat) → Vect α n → Vect β n → Vect (α × β) n
  | 0, .nil, .nil => .nil
  | k + 1, .cons x xs, .cons y ys => .cons (x, y) (zip k xs ys)
```

# 연습문제
%%%
tag := "indexed-families-exercises"
%%%


의존 타입으로 프로그래밍하는 감각은 직접 코드를 써 봐야 기를 수 있다. 그래서 이 절의 연습문제는 특히 중요하다. 각 문제를 풀면서 코드를 바꿔 보고 타입 검사기가 어떤 실수를 잡아내고 어떤 실수는 놓치는지 확인하라. 오류 메시지에 익숙해지는 데도 좋은 방법이다.

 * {anchorName VectZip}`Vect.zip`으로 오리건에서 가장 높은 봉우리 세 곳과 덴마크에서 가장 높은 봉우리 세 곳을 짝지었을 때 올바른 답이 나오는지 다시 확인하라. {anchorName Vect}`Vect`에는 {anchorName otherEx}`List`와 같은 간편한 구문이 없으므로 {anchorTerm exerciseDefs}`oregonianPeaks : Vect String 3`와 {anchorTerm exerciseDefs}`danishPeaks : Vect String 3`를 먼저 정의해 두면 도움이 된다.

 * 타입이 {anchorTerm exerciseDefs}`(α → β) → Vect α n → Vect β n`인 함수 {anchorName exerciseDefs}`Vect.map`을 정의하라.

 * 두 {anchorName Vect}`Vect`의 원소를 한 쌍씩 함수에 적용해 결합하는 {anchorName exerciseDefs}`Vect.zipWith` 함수를 정의하라. 타입은 {anchorTerm exerciseDefs}`(α → β → γ) → Vect α n → Vect β n → Vect γ n`여야 한다.

 * 쌍을 담은 {anchorName Vect}`Vect` 하나를 두 {anchorName Vect}`Vect`의 쌍으로 나누는 함수 {anchorName exerciseDefs}`Vect.unzip`을 정의하라. 타입은 {anchorTerm exerciseDefs}`Vect (α × β) n → Vect α n × Vect β n`이어야 한다.

 * {anchorName Vect}`Vect`의 _맨 뒤_에 원소를 추가하는 함수 {anchorName exerciseDefs}`Vect.push`를 정의하라. 타입은 {anchorTerm exerciseDefs}`Vect α n → α → Vect α (n + 1)`여야 하고 {anchorTerm snocSnowy}`#eval Vect.push (.cons "snowy" .nil) "peaks"`를 실행하면 {anchorInfo snocSnowy}`Vect.cons "snowy" (Vect.cons "peaks" (Vect.nil))`가 나와야 한다.

 * {anchorName Vect}`Vect`의 원소 순서를 뒤집는 함수 {anchorName exerciseDefs}`Vect.reverse`를 정의하라.

 * 타입이 {anchorTerm exerciseDefs}`(n : Nat) → Vect α (k + n) → Vect α k`인 함수 {anchorName exerciseDefs}`Vect.drop`을 정의하라. {anchorTerm ejerBavnehoej}`#eval danishPeaks.drop 2`를 실행해 {anchorInfo ejerBavnehoej}`Vect.cons "Ejer Bavnehøj" (Vect.nil)`가 나오는지 확인하라.

 * {anchorName Vect}`Vect`의 처음 {anchorName take}`n`개 원소를 반환하는 함수 {anchorName take}`Vect.take`를 타입 {anchorTerm take}`(n : Nat) → Vect α (k + n) → Vect α n`로 정의하라. 예를 하나 들어 의도대로 동작하는지 확인하라.
