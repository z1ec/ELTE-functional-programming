{- Progress Task 10 — Variant A -}

{- Your Neptun code:    G9ZVX2      -}

{-
    Write the function sumGreater: the sum of the values of the tree that are GREATER than k.

    Example (the tree below):  sumGreater 4 tree  =  20        (5 + 7 + 8)

             5
           /   \
          3     7
         / \     \
        1   2     8

    How to test: remove the "-- " in front of ONE "main = print ..." line below and run
        runghc PT10_A.hs
    The value after the last "--" on that line is the expected output.
    (You can also load the file in GHCi and type the expression.)

    When you are done: in Teams, open the assignment "PT 10", attach THIS file and press "Turn in".
-}

data Tree a = Node a (Tree a) (Tree a)
            | Leaf
            deriving (Show)

tree :: Tree Int
tree = Node 5 (Node 3 (Node 1 Leaf Leaf) (Node 2 Leaf Leaf)) (Node 7 Leaf (Node 8 Leaf Leaf))

sumGreater :: Int -> Tree Int -> Int
sumGreater _ Leaf = 0
sumGreater k (Node x l r) = (if x > k then x else 0) + (sumGreater k l) + (sumGreater k r)

-- main = print (sumGreater 4 tree)  -- 20
-- main = print (sumGreater 0 tree)  -- 26
-- main = print (sumGreater 8 tree)  -- 0
-- main = print (sumGreater 1 Leaf)  -- 0
