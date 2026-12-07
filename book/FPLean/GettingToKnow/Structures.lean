module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

example_module Examples.Intro

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "구조체" =>
%%%
tag := "structures"
file := "Structures"
%%%

프로그램을 작성할 때는 보통 풀려는 문제에서 어떤 개념을 다루는지 파악하고, 그 개념을 코드로 어떻게 표현할지 정하는 일부터 시작한다.
어떤 개념은 더 단순한 개념 몇 가지를 모아 놓은 것이다. 이럴 때는 구성 요소를 하나로 묶어 의미 있는 이름을 붙이면 편리하다.
Lean에서 이런 묶음을 *구조체*(structure)라고 한다. C나 Rust의 {c}`struct`, C#의 {CSharp}`record`와 비슷하다.

구조체를 정의하면 다른 어떤 타입으로도 축약할 수 없는 새 타입이 생긴다.
서로 다른 개념을 나타내는 구조체가 같은 종류의 데이터를 담기도 하므로 이런 구별은 유용하다.
예를 들어 평면 위의 점은 직교 좌표로도 극좌표로도 나타낼 수 있다. 두 경우 모두 부동소수점 수 한 쌍으로 표현한다.
구조체를 따로 정의하면 API를 쓰는 사람이 두 좌표를 혼동하는 일을 막을 수 있다.

Lean에서 *부동소수점 수*(floating-point number)의 타입은 {anchorName zeroFloat}`Float`이다. 수는 다음처럼 익숙한 방식으로 적는다.

```anchorTerm onePointTwo
#check 1.2
```


```anchorInfo onePointTwo
1.2 : Float
```


```anchorTerm negativeLots
#check -454.2123215
```


```anchorInfo negativeLots
-454.2123215 : Float
```


```anchorTerm zeroPointZero
#check 0.0
```


```anchorInfo zeroPointZero
0.0 : Float
```

소수점을 써서 수를 적으면 Lean은 타입을 {anchorName zeroFloat}`Float`으로 추론한다. 소수점을 생략하면 타입을 명시해야 할 수도 있다.

```anchorTerm zeroNat
#check 0
```


```anchorInfo zeroNat
0 : Nat
```



```anchorTerm zeroFloat
#check (0 : Float)
```


```anchorInfo zeroFloat
0 : Float
```



직교 좌표로 나타낸 점은 {anchorName Point}`x`와 {anchorName Point}`y`라는 두 *필드*(field)를 갖는 구조체다. 두 필드의 타입은 모두 {anchorName zeroFloat}`Float`이다.
{kw}`structure` 키워드로 다음과 같이 선언한다.


```anchor Point
structure Point where
  x : Float
  y : Float
```

이 선언으로 {anchorName Point}`Point`라는 새 구조체 타입이 생긴다.
구조체 값을 만들 때는 보통 중괄호 안에 모든 필드의 값을 적는다.
직교 좌표계에서 원점은 {anchorName Point}`x`와 {anchorName Point}`y`가 모두 0인 점이다.

```anchor origin
def origin : Point := { x := 0.0, y := 0.0 }
```

{anchorTerm originEval}`#eval origin`의 결과는 {anchorName origin}`origin`의 정의와 무척 비슷하다.

```anchorInfo originEval
{ x := 0.000000, y := 0.000000 }
```


구조체는 여러 데이터를 한데 묶어 이름을 붙이고 하나의 값으로 다루는 수단이므로, 묶음에서 개별 필드를 꺼내는 일도 중요하다.
C, Python, Rust, JavaScript에서처럼 *점 표기법*(dot notation)으로 필드에 접근한다.

```anchorTerm originx
#eval origin.x
```

```anchorInfo originx
0.000000
```


```anchorTerm originy
#eval origin.y
```

```anchorInfo originy
0.000000
```

:::paragraph
이 표기법을 써서 구조체를 인수로 받는 함수를 정의할 수 있다.
예를 들어 두 점을 더하려면 좌표끼리 더한다. 따라서 다음 식을 평가하면

```anchorTerm addPointsEx
#eval addPoints { x := 1.5, y := 32 } { x := -8, y := 0.2 }
```

다음 결과가 나와야 한다.

```anchorInfo addPointsEx
{ x := -6.500000, y := 32.200000 }
```
:::

이 함수는 {anchorName Point}`Point` 타입의 인수 두 개를 받는다. 각각의 이름은 {anchorName addPoints}`p1`과 {anchorName addPoints}`p2`다.
두 점 {anchorName addPoints}`p1`과 {anchorName addPoints}`p2`에서 {anchorName addPoints}`x` 필드끼리, {anchorName addPoints}`y` 필드끼리 더해 새 점을 만든다.

```anchor addPoints
def addPoints (p1 : Point) (p2 : Point) : Point :=
  { x := p1.x + p2.x, y := p1.y + p2.y }
```


마찬가지로 두 점 사이의 거리도 다음과 같이 계산할 수 있다. 두 점의 {anchorName Point}`x` 좌표끼리 뺀 값과 {anchorName Point}`y` 좌표끼리 뺀 값을 각각 제곱하고, 두 제곱의 합에 제곱근을 취한다.

```anchor distance
def distance (p1 : Point) (p2 : Point) : Float :=
  Float.sqrt (((p2.x - p1.x) ^ 2.0) + ((p2.y - p1.y) ^ 2.0))
```

예를 들어 $`(1, 2)`와 $`(5, -1)` 사이의 거리는 $`5`이다.

```anchorTerm evalDistance
#eval distance { x := 1.0, y := 2.0 } { x := 5.0, y := -1.0 }
```

```anchorInfo evalDistance
5.000000
```



서로 다른 구조체가 같은 이름의 필드를 가질 수 있다.
3차원 공간의 점을 나타내는 데이터 타입에도 {anchorName Point3D}`x`와 {anchorName Point3D}`y` 필드를 두고, 그 이름을 써서 값을 만들 수 있다.

```anchor Point3D
structure Point3D where
  x : Float
  y : Float
  z : Float
```

```anchor origin3D
def origin3D : Point3D := { x := 0.0, y := 0.0, z := 0.0 }
```

따라서 중괄호 구문으로 구조체 값을 만들려면 Lean이 그 자리의 *기대 타입*(expected type)을 알아야 한다.
타입을 알 수 없으면 Lean은 구조체 값을 만들 수 없다. 다음 예를 보자.

```anchorTerm originNoType
#check { x := 0.0, y := 0.0 }
```

다음과 같은 오류가 난다.

```anchorError originNoType
invalid {...} notation, expected type is not known
```


이럴 때도 타입을 명시하면 해결된다.

```anchorTerm originWithAnnot
#check ({ x := 0.0, y := 0.0 } : Point)
```


```anchorInfo originWithAnnot
{ x := 0.0, y := 0.0 } : Point
```


Lean에서는 더 간결하게 쓸 수 있도록 구조체의 타입을 중괄호 안에 명시하는 방법도 제공한다.

```anchorTerm originWithAnnot2
#check { x := 0.0, y := 0.0 : Point}
```


```anchorInfo originWithAnnot2
{ x := 0.0, y := 0.0 } : Point
```


# 구조체 갱신
%%%
tag := "updating-structures"
%%%

{anchorName zeroXBad}`Point`의 {anchorName zeroXBad}`x` 필드를 {anchorTerm zeroX}`0`으로 바꾸는 함수 {anchorName zeroXBad}`zeroX`를 생각해 보자.
대다수 프로그래밍 언어에서 이런 설명을 들으면 {anchorName Point}`x`가 가리키는 메모리 위치에 새 값을 덮어쓴다고 이해할 것이다.
그런데 Lean은 함수형 프로그래밍 언어다.
함수형 프로그래밍에서 이런 설명은 거의 언제나 {anchorName Point}`Point`를 새로 만들어 {anchorName Point}`x` 필드는 새 값을, 나머지 필드는 입력에 있던 값을 그대로 가리키게 한다는 뜻이다.
이 설명을 그대로 따라 {anchorName zeroXBad}`zeroX`를 작성할 수 있다. {anchorName Point}`x`에 새 값을 적고 {anchorName Point}`y`의 값은 직접 옮겨 적는다.

```anchor zeroXBad
def zeroX (p : Point) : Point :=
  { x := 0, y := p.y }
```

이렇게 작성하면 몇 가지 단점이 있다.
우선 구조체에 필드를 하나 추가할 때마다 어느 필드든 갱신하는 코드를 모두 고쳐야 하므로 유지 보수가 어렵다.
또 같은 타입인 필드가 여럿이면 코드를 복사해 붙여 넣다가 같은 값을 두 필드에 넣거나 두 필드의 값을 뒤바꾸기 쉽다.
게다가 프로그램이 길어지고 기계적으로 적어야 할 코드도 늘어난다.

Lean에서는 *구조체 갱신*(updating structures) 구문으로 원하는 필드만 바꾸고 나머지는 그대로 둘 수 있다.
구조체를 초기화할 때 {kw}`with` 키워드를 쓰면 된다.
{kw}`with` 앞에는 그대로 쓸 필드의 값을 가져올 구조체를, 뒤에는 바꿀 필드와 새 값을 적는다.
예를 들어 {anchorName zeroX}`zeroX`를 정의할 때는 {anchorName Point}`x`의 새 값만 적으면 된다.

```anchor zeroX
def zeroX (p : Point) : Point :=
  { p with x := 0 }
```

이 구문은 기존 값과 일부 필드를 공유하는 새 값을 만든다는 점을 기억하자. 기존 값은 바뀌지 않는다.
예를 들어 다음 점 {anchorName fourAndThree}`fourAndThree`을 보자.

```anchor fourAndThree
def fourAndThree : Point :=
  { x := 4.3, y := 3.4 }
```

이 점을 평가하고, {anchorName zeroX}`zeroX`로 갱신한 결과를 평가한 뒤, 원래 점을 다시 평가하면 처음과 같은 값이 나온다.

```anchorTerm fourAndThreeEval
#eval fourAndThree
```


```anchorInfo fourAndThreeEval
{ x := 4.300000, y := 3.400000 }
```


```anchorTerm zeroXFourAndThreeEval
#eval zeroX fourAndThree
```


```anchorInfo zeroXFourAndThreeEval
{ x := 0.000000, y := 3.400000 }
```


```anchorTerm fourAndThreeEval
#eval fourAndThree
```


```anchorInfo fourAndThreeEval
{ x := 4.300000, y := 3.400000 }
```


구조체를 갱신해도 원래 구조체가 변하지 않으므로 기존 값을 바탕으로 새 값을 계산하는 코드의 동작을 파악하기가 쉽다.
새 필드의 값으로 어떤 식을 적더라도, 그 식에서 원래 구조체를 참조하는 곳은 모두 처음과 같은 필드 값을 가리킨다.




# 구조체의 내부 동작
%%%
tag := "behind-the-scenes"
%%%

모든 구조체에는 *생성자*(constructor)가 있다.
여기서 ‘생성자’라는 말의 뜻을 짚고 넘어가자.
Java나 Python 같은 언어에서는 데이터 타입을 초기화할 때 생성자가 임의의 코드를 실행할 수 있다.
Lean에서 생성자는 새로 할당한 자료구조에 저장할 데이터를 모으는 역할만 한다.
데이터를 미리 가공하거나 잘못된 인수를 거부하는 사용자 정의 생성자를 만들 수는 없다.
두 문맥에서 ‘생성자’는 서로 관련은 있지만 조금 다른 뜻으로 쓰인다.


구조체 이름이 {lit}`S`이면 생성자의 기본 이름은 {lit}`S.mk`이다.
여기서 {lit}`S`는 이름 공간을 지정하고 {lit}`mk`는 생성자 자체의 이름이다.
중괄호로 초기화하는 대신 생성자를 직접 적용할 수도 있다.

```anchorTerm checkPointMk
#check Point.mk 1.5 2.8
```

다만 Lean에서는 보통 이 방식을 권장하지 않는다. Lean이 결과를 보여 줄 때도 표준 구조체 초기화 구문을 쓴다.

```anchorInfo checkPointMk
{ x := 1.5, y := 2.8 } : Point
```


생성자도 함수 타입을 가지므로 함수가 필요한 곳이면 어디든 쓸 수 있다.
예를 들어 {anchorName Pointmk}`Point.mk`는 {anchorName Point}`x`와 {anchorName Point}`y`에 해당하는 {anchorName Point}`Float` 값 두 개를 받아 새 {anchorName Point}`Point`를 반환하는 함수다.

```anchorTerm Pointmk
#check (Point.mk)
```

```anchorInfo Pointmk
Point.mk : Float → Float → Point
```

생성자에 다른 이름을 붙이려면 구조체 선언의 필드 목록 앞에 원하는 이름과 콜론 두 개를 적는다.
예를 들어 {anchorName Pointmk}`Point.mk` 대신 {anchorName PointCtorNameName}`Point.point`를 쓰려면 다음과 같이 선언한다.

```anchor PointCtorName
structure Point where
  point ::
  x : Float
  y : Float
```

구조체를 선언하면 생성자와 함께 각 필드의 값을 읽는 접근 함수도 하나씩 정의된다.
접근 함수는 구조체의 이름 공간에 속하며 필드와 이름이 같다.
{anchorName Point}`Point`의 경우 {anchorName Pointx}`Point.x`와 {anchorName Pointy}`Point.y`라는 접근 함수가 생긴다.

```anchorTerm Pointx
#check (Point.x)
```

```anchorInfo Pointx
Point.x : Point → Float
```

```anchorTerm Pointy
#check (Point.y)
```

```anchorInfo Pointy
Point.y : Point → Float
```


Lean이 내부적으로 중괄호 구문을 구조체 생성자 호출로 바꾸듯이, 앞서 정의한 {anchorName addPoints}`addPoints`에서 점 뒤에 붙인 {anchorName addPoints}`x`도 {anchorName addPoints}`x` 접근 함수 호출로 바꾼다.
따라서 {anchorTerm originx}`#eval origin.x`와 {anchorTerm originx1}`#eval Point.x origin`의 결과는 모두 다음과 같다.

```anchorInfo originx1
0.000000
```


점 표기법으로는 구조체 필드에 접근할 수 있을 뿐 아니라 인수의 개수에 관계없이 함수를 호출할 수도 있다.
일반적인 형태는 {lit}`TARGET.f ARG1 ARG2 ...`이다.
{lit}`TARGET`의 타입이 {lit}`T`이면 {lit}`T.f`라는 함수를 호출한다.
이때 {lit}`TARGET`은 함수가 받는 인수 중 타입이 {lit}`T`인 가장 왼쪽 자리에 들어간다. 보통은 첫째 자리지만 항상 그렇지는 않다. 나머지 자리에는 {lit}`ARG1 ARG2 ...`가 순서대로 들어간다.
예를 들어 {anchorName Inline}`String`은 {anchorName stringAppendDot}`append` 필드를 가진 구조체가 아니지만, 문자열에 점을 붙여 {anchorName stringAppend}`String.append`를 호출할 수 있다.

```anchorTerm stringAppendDot
#eval "one string".append " and another"
```

```anchorInfo stringAppendDot
"one string and another"
```

이 예에서 {lit}`TARGET`은 {anchorTerm stringAppendDot}`"one string"`을, {lit}`ARG1`은 {anchorTerm stringAppendDot}`" and another"`를 가리킨다.

{anchorName modifyBoth}`Point.modifyBoth`는 {lit}`Point` 이름 공간에 정의한 {anchorName modifyBothTest}`modifyBoth` 함수다. 이 함수는 {anchorName Point}`Point`의 두 필드에 각각 같은 함수를 적용한다.

```anchor modifyBoth
def Point.modifyBoth (f : Float → Float) (p : Point) : Point :=
  { x := f p.x, y := f p.y }
```

{anchorName Point}`Point` 타입의 인수가 함수 인수 뒤에 오지만, 이때도 점 표기법을 쓸 수 있다.

```anchorTerm modifyBothTest
#eval fourAndThree.modifyBoth Float.floor
```

```anchorInfo modifyBothTest
{ x := 4.000000, y := 3.000000 }
```

여기서 {lit}`TARGET`은 {anchorName fourAndThree}`fourAndThree`을, {lit}`ARG1`은 {anchorName modifyBothTest}`Float.floor`를 가리킨다.
점 왼쪽의 값이 들어갈 자리는 인수 중 타입이 처음으로 일치하는 자리이기 때문이다. 이 자리가 꼭 첫 번째일 필요는 없다.

# 연습문제
%%%
tag := "structure-exercises"
%%%

 * 직육면체의 높이, 너비, 깊이를 각각 {anchorName RectangularPrism}`Float` 값으로 담는 구조체 {anchorName RectangularPrism}`RectangularPrism`을 정의하라.
 * 직육면체의 부피를 계산하는 함수 {anchorTerm RectangularPrism}`volume : RectangularPrism → Float`를 정의하라.
 * 선분을 두 끝점으로 나타내는 구조체 {anchorName RectangularPrism}`Segment`와 선분의 길이를 계산하는 함수 {lit}`length : Segment → Float`를 정의하라. {anchorName RectangularPrism}`Segment`에는 필드를 두 개까지만 두어라.
 * {anchorName RectangularPrism}`RectangularPrism`을 선언하면 어떤 이름들이 생기는가?
 * 다음과 같이 {anchorName Hamster}`Hamster`와 {anchorName Book}`Book`을 선언하면 어떤 이름들이 생기는가? 각각의 타입은 무엇인가?

    ```anchor Hamster
    structure Hamster where
      name : String
      fluffy : Bool
    ```

    ```anchor Book
    structure Book where
      makeBook ::
      title : String
      author : String
      price : Float
    ```
