-- Mandatory Endterm Assignment — Magical Forest Creatures Tracker

{- Your Neptun code:     G9ZVX2     -}

-- You manage a registry of magical forest creatures (a list of Creature records)
-- and a binary search tree of creatures (Forest), ordered by their danger level.
--
-- Scoring (100 points): the points of each task are in its title. All tests pass -> full points;
-- some tests pass -> a proportional part. Do not change the data definitions or type signatures.
-- Do not import anything. Helper functions are allowed everywhere.
--
-- Replace every `undefined` with your solution.
--
-- How to test:
--   runghc  Remove the "-- " in front of ONE "main = print ..." line, save the file,
--           and run   runghc MagicalForest.hs   in the terminal.
--           The value after the last "--" on that line is the expected output.
--           Only one main can be active at a time.
--   GHCi    Run   ghci MagicalForest.hs   and type any expression, e.g. the part inside print ( ).
--           After editing the file, type  :r  to reload it.

------------------------------------------------------------------------
-- Data definitions and sample data
------------------------------------------------------------------------

data Creature = Creature
  { cname     :: String
  , species   :: String
  , danger    :: Int
  , energy    :: Int
  , isVisible :: Bool
  } deriving (Show, Eq)

data Forest = Leaf | Node Creature Forest Forest
  deriving (Show, Eq)

griffin  = Creature "Aurelia" "Griffin"       6  80 True
phoenix  = Creature "Ignis"   "Phoenix"       2  95 True
basilisk = Creature "Vex"     "Basilisk"     10  60 False
unicorn  = Creature "Sylph"   "Unicorn"       4  75 True
dragon   = Creature "Cinder"  "Dragon"        9  90 True
troll    = Creature "Bramble" "Troll"         7  50 False
sprite   = Creature "Pip"     "Forest Sprite" 1  45 False
werewolf = Creature "Riven"   "Werewolf"      8  65 False

allCreatures :: [Creature]
allCreatures = [griffin, phoenix, basilisk, unicorn, dragon, troll, sprite, werewolf]

-- A binary search tree ordered by danger (root = level 1):
--
--                 Aurelia (d=6, e=80, vis)
--                 /                      \
--       Ignis (d=2, e=95, vis)      Riven (d=8, e=65, hid)
--         /             \              /             \
--   Pip (1,45,hid)  Sylph (4,75,vis) Bramble (7,50,hid) Cinder (9,90,vis)
forest1 :: Forest
forest1 =
  Node griffin
    (Node phoenix (Node sprite Leaf Leaf) (Node unicorn Leaf Leaf))
    (Node werewolf (Node troll Leaf Leaf) (Node dragon Leaf Leaf))

-- Another binary search tree ordered by danger:
--
--                 Bramble (d=7, e=50, hid)
--                 /                      \
--       Sylph (d=4, e=75, vis)      Cinder (d=9, e=90, vis)
--         /                                        \
--   Ignis (2,95,vis)                          Vex (10,60,hid)
forest2 :: Forest
forest2 =
  Node troll
    (Node unicorn (Node phoenix Leaf Leaf) Leaf)
    (Node dragon Leaf (Node basilisk Leaf Leaf))

------------------------------------------------------------------------
-- 1. (6 points) Return all hidden creatures (isVisible is False),
--    keeping their original order.
------------------------------------------------------------------------

hiddenCreatures :: [Creature] -> [Creature]
hiddenCreatures cs = [ unit | unit <- cs, isVisible unit == False]

-- main = print (map cname (hiddenCreatures allCreatures))                               -- ["Vex","Bramble","Pip","Riven"]
-- main = print ((hiddenCreatures allCreatures == [basilisk, troll, sprite, werewolf]))  -- True
-- main = print (hiddenCreatures [griffin, phoenix])                                     -- []
-- main = print (hiddenCreatures [])                                                     -- []

------------------------------------------------------------------------
-- 2. (6 points) Return the names (cname) of all creatures whose energy
--    is strictly less than the given limit, keeping their original order.
------------------------------------------------------------------------

lowEnergyNames :: Int -> [Creature] -> [String]
lowEnergyNames limit cs = [ cname unit | unit <- cs, energy unit < limit ]

-- main = print (lowEnergyNames 65 allCreatures)        -- ["Vex","Bramble","Pip"]
-- main = print (lowEnergyNames 80 [unicorn, griffin])  -- ["Sylph"]
-- main = print (lowEnergyNames 45 allCreatures)        -- []
-- main = print (lowEnergyNames 100 [])                 -- []

------------------------------------------------------------------------
-- 3. (8 points) Compute the average danger level of all visible creatures.
--    Return 0.0 if the list is empty or no creature is visible.
------------------------------------------------------------------------

averageVisibleDanger :: [Creature] -> Double
averageVisibleDanger [] = 0.0
averageVisibleDanger cs = if length validUnits == 0 then 0.00 else fromIntegral (sum validUnits) / fromIntegral (length validUnits)
    where
        validUnits = [ danger unit | unit <- cs, isVisible unit == True ]



-- main = print (averageVisibleDanger allCreatures)        -- 5.25
-- main = print (averageVisibleDanger [phoenix, unicorn])  -- 3.0
-- main = print (averageVisibleDanger [basilisk, troll])   -- 0.0
-- main = print (averageVisibleDanger [])                  -- 0.0

------------------------------------------------------------------------
-- 4. (10 points) Insert a creature into a binary search tree ordered by
--    danger: smaller danger goes to the left subtree, greater or equal
--    goes to the right subtree.
------------------------------------------------------------------------

insertCreature :: Creature -> Forest -> Forest
insertCreature c Leaf = Node c Leaf Leaf
insertCreature c (Node x l r)
  | danger c < danger x = Node x (insertCreature c l) r
  | otherwise = Node x l (insertCreature c r)

-- main = print (insertCreature griffin Leaf)                                                                                                                                    -- Node (Creature {cname = "Aurelia", species = "Griffin", danger = 6, energy = 80, isVisible = True}) Leaf Leaf
-- main = print ((insertCreature unicorn (insertCreature dragon (insertCreature griffin Leaf)) == Node griffin (Node unicorn Leaf Leaf) (Node dragon Leaf Leaf)))                -- True
-- main = print ((insertCreature sprite (insertCreature phoenix (insertCreature unicorn Leaf)) == Node unicorn (Node phoenix (Node sprite Leaf Leaf) Leaf) Leaf))                -- True
-- main = print ((insertCreature (Creature "Clone" "Griffin" 6 50 True) (Node griffin Leaf Leaf) == Node griffin Leaf (Node (Creature "Clone" "Griffin" 6 50 True) Leaf Leaf)))  -- True

------------------------------------------------------------------------
-- 5. (8 points) Count how many creatures in the forest have energy
--    at least k (energy >= k).
------------------------------------------------------------------------

countEnergetic :: Int -> Forest -> Int
countEnergetic _ Leaf = 0
countEnergetic k (Node x l r) = (if energy x >= k then 1 else 0) + countEnergetic k l + countEnergetic k r 

-- main = print (countEnergetic 80 forest1)  -- 3
-- main = print (countEnergetic 95 forest1)  -- 1
-- main = print (countEnergetic 70 forest2)  -- 3
-- main = print (countEnergetic 50 Leaf)     -- 0

------------------------------------------------------------------------
-- 6. (10 points) Collect all creatures in the forest that are both
--    peaceful (danger <= 4) and visible (isVisible is True).
--    Order: root first, then left subtree, then right subtree.
------------------------------------------------------------------------

peacefulVisible :: Forest -> [Creature]
peacefulVisible Leaf = []
peacefulVisible (Node x l r) = (if danger x <= 4 && isVisible x then [x] else []) ++ peacefulVisible l ++ peacefulVisible r

-- main = print (map cname (peacefulVisible forest1))              -- ["Ignis","Sylph"]
-- main = print ((peacefulVisible forest1 == [phoenix, unicorn]))  -- True
-- main = print (map cname (peacefulVisible forest2))              -- ["Sylph","Ignis"]
-- main = print (peacefulVisible Leaf)                             -- []

------------------------------------------------------------------------
-- 7. (16 points) Remove the creature with the given name (cname) from
--    a danger-ordered BST, keeping the BST structure. If no creature
--    has that name, return the forest unchanged.
--    Deletion rules:
--      * no children  -> replace with Leaf
--      * one child    -> replace with that child
--      * two children -> replace with the creature of smallest danger
--        in the right subtree (the leftmost node of the right subtree),
--        and remove that creature from the right subtree.
--    All creatures in any test forest have distinct names and danger levels.
------------------------------------------------------------------------

removeByName :: String -> Forest -> Forest
removeByName _ Leaf = Leaf 
removeByName target (Node x l r)
  | cname x == target = deleteNode l r
  | otherwise = Node x (removeByName target l) (removeByName target r)

deleteNode :: Forest -> Forest -> Forest
deleteNode Leaf Leaf = Leaf
deleteNode Leaf r = r
deleteNode l Leaf = l
deleteNode l r = Node m l (removeByName (cname m) r)
  where
    m = mostSub r

mostSub :: Forest -> Creature
mostSub (Node x Leaf _) = x
mostSub (Node _ l _) = mostSub l


-- main = print ((removeByName "Pip" forest1 == Node griffin (Node phoenix Leaf (Node unicorn Leaf Leaf)) (Node werewolf (Node troll Leaf Leaf) (Node dragon Leaf Leaf))))     -- True
-- main = print ((removeByName "Sylph" forest2 == Node troll (Node phoenix Leaf Leaf) (Node dragon Leaf (Node basilisk Leaf Leaf))))                                           -- True
-- main = print ((removeByName "Cinder" forest2 == Node troll (Node unicorn (Node phoenix Leaf Leaf) Leaf) (Node basilisk Leaf Leaf)))                                         -- True
-- main = print ((removeByName "Aurelia" forest1 == Node troll (Node phoenix (Node sprite Leaf Leaf) (Node unicorn Leaf Leaf)) (Node werewolf Leaf (Node dragon Leaf Leaf))))  -- True
-- main = print ((removeByName "Unknown" forest2 == forest2))                                                                                                                  -- True
-- main = print (removeByName "Ignis" Leaf)                                                                                                                                    -- Leaf

------------------------------------------------------------------------
-- 8. (12 points) Traverse the forest in level-order (breadth-first):
--    root first (level 1), then all creatures on level 2 from left to
--    right, then level 3 from left to right, and so on.
--    Return each creature's cname.
------------------------------------------------------------------------

levelNames :: Forest -> [String]
levelNames t = bfs [t]

bfs :: [Forest] -> [String]
bfs [] = []
bfs (Leaf : rest) = bfs rest
bfs (Node x l r : rest) = cname x : bfs (rest ++ [l, r])

-- main = print (levelNames forest1)                   -- ["Aurelia","Ignis","Riven","Pip","Sylph","Bramble","Cinder"]
-- main = print (levelNames forest2)                   -- ["Bramble","Sylph","Cinder","Ignis","Vex"]
-- main = print (levelNames (Node phoenix Leaf Leaf))  -- ["Ignis"]
-- main = print (levelNames Leaf)                      -- []

------------------------------------------------------------------------
-- 9. (12 points) Find every direct parent-child pair in the forest where
--    the child's energy is strictly less than its parent's energy.
--    Return (childName, childEnergy) for each such child.
--    Order: at each node, check its left child, then its right child,
--    then continue with the left subtree and the right subtree.
------------------------------------------------------------------------

tiredChildren :: Forest -> [(String, Int)]
tiredChildren Leaf = []
tiredChildren (Node x l r) = checkChild x l ++ checkChild x r ++ tiredChildren l ++ tiredChildren r

checkChild :: Creature -> Forest -> [(String, Int)]
checkChild _ Leaf = []
checkChild p (Node c _ _) = if energy c < energy p then [(cname c, energy c)] else []

-- main = print (tiredChildren forest1)                                      -- [("Riven",65),("Pip",45),("Sylph",75),("Bramble",50)]
-- main = print (tiredChildren forest2)                                      -- [("Vex",60)]
-- main = print (tiredChildren (Node sprite (Node phoenix Leaf Leaf) Leaf))  -- []
-- main = print (tiredChildren Leaf)                                         -- []

------------------------------------------------------------------------
-- 10. (12 points) Find every pair of left and right direct child nodes
--     (sharing the same parent) where both siblings have isVisible True.
--     Return (leftName, rightName) for each matching pair.
--     Order: current node's children first, then left subtree, then right subtree.
------------------------------------------------------------------------

visibleSiblings :: Forest -> [(String, String)]
visibleSiblings Leaf = []
visibleSiblings (Node _ l r) = bothVisible l r ++ visibleSiblings l ++ visibleSiblings r

bothVisible :: Forest -> Forest -> [(String, String)]
bothVisible (Node a _ _) (Node b _ _) = if isVisible a && isVisible b then [(cname a, cname b)] else []
bothVisible _ _ = []

-- main = print (visibleSiblings forest2)                                                                                                   -- [("Sylph","Cinder")]
-- main = print (visibleSiblings forest1)                                                                                                   -- []
-- main = print (visibleSiblings (Node basilisk (Node griffin (Node phoenix Leaf Leaf) (Node unicorn Leaf Leaf)) (Node dragon Leaf Leaf)))  -- [("Aurelia","Cinder"),("Ignis","Sylph")]
-- main = print (visibleSiblings Leaf)                                                                                                      -- []
