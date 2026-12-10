{-# LANGUAGE ParallelListComp #-}
-- Week 12 — Mock Endterm
--
-- Replace every `undefined` with your solution.
--
-- How to test:
--   runghc  Remove the "-- " in front of ONE "main = print ..." line, save the file,
--           and run   runghc mock_endterm.hs   in the terminal.
--           The value after the last "--" on that line is the expected output.
--           Only one main can be active at a time.
--   GHCi    Run   ghci mock_endterm.hs   and type any expression, e.g. the part inside print ( ).
--           After editing the file, type  :r  to reload it.
--
-- The data is given at the top, the signatures are commented out.
-- Treat this like the real exam (90 minutes, 10 tasks x 10 points = 100 points).
-- For each task: remove the "--" in front of the signature, write the solution, and test it.
-- The file must compile at the end!

import Data.List

-- WRITE YOUR NAME AND NEPTUN CODE HERE !!

-----------------------------------------------------------

data Depot = Depot {depotName :: String, depotID :: Int} deriving (Show, Eq)

data Zone = Zone {zoneName :: String, zoneID :: Int} deriving (Show, Eq)

data Courier = Courier {courierID :: Int, courierName :: String, depot :: Depot, loads :: [Int]}

data Order = Order {orderID :: Int, orderTitle :: String, orderZone :: Zone, weights :: [Int]} deriving (Show)




courier1 = Courier {courierID = 1, courierName = "Anna", depot = depot1, loads = [12, 28, 10]}
courier2 = Courier {courierID = 2, courierName = "Bela", depot = depot1, loads = [15, 20, 25]}
courier3 = Courier {courierID = 3, courierName = "Clara", depot = depot2, loads = [30, 10, 30]}
courier4 = Courier {courierID = 4, courierName = "Daniel", depot = depot2, loads = [20, 20, 20]}

depot1 = Depot {depotName = "Central Hub", depotID = 1}
depot2 = Depot {depotName = "East Hub", depotID = 2}
depot3 = Depot {depotName = "West Hub", depotID = 3}




order1 = Order {orderID = 2001, orderTitle = "Books", orderZone = zone1, weights = [3, 5, 2]}
order2 = Order {orderID = 2002, orderTitle = "Monitor", orderZone = zone1, weights = [8, 4]}
order3 = Order {orderID = 2003, orderTitle = "Lamp", orderZone = zone2, weights = [6, 6]}
order4 = Order {orderID = 2004, orderTitle = "Tools", orderZone = zone3, weights = [15, 10, 5]}
order5 = Order {orderID = 2005, orderTitle = "Coffee", orderZone = zone3, weights = [2, 2, 2]}
order6 = Order {orderID = 2006, orderTitle = "Chair", orderZone = zone1, weights = [12, 8]}

zone1 = Zone {zoneName = "Downtown", zoneID = 101}
zone2 = Zone {zoneName = "Suburbs", zoneID = 102}
zone3 = Zone {zoneName = "Harbor", zoneID = 103}




ordersList :: [Order]
ordersList = [order1, order2, order3, order4, order5, order6]

couriersList :: [Courier]
couriersList = [courier1, courier2, courier3, courier4]

-----------------------------------------------------------

{- 1. (10 points)
Given a list of urgency levels ("Urgent" or "Normal") and a list of distances in km,
produce a list of dispatch decisions:
  - "Express"  if urgency is "Urgent" and distance <= 20
  - "Priority" if urgency is "Urgent" and distance > 20
  - "Standard" if urgency is "Normal" and distance <= 50
  - "Hold"     otherwise
If the lists have different lengths, stop at the end of the shorter one.
Parallel list comprehension must be used.
Non-parallel solutions are also accepted, for max 8 points.
-}

dispatchDecisions :: [String] -> [Int] -> [String]
dispatchDecisions list numbers = [ if l == "Urgent" && n <= 20 then "Express" else (if l == "Urgent" && n > 20 then "Priority" else (if l == "Normal" && n <= 50 then "Standart" else "Hold")) | l <- list | n <- numbers]

-- main = print (dispatchDecisions ["Urgent","Urgent","Normal","Normal"] [10,35,50,80])  -- ["Express","Priority","Standard","Hold"]
-- main = print (dispatchDecisions ["Urgent","Normal","Urgent"] [20,51])                 -- ["Express","Hold"]
-- main = print (dispatchDecisions [] [10,20])                                           -- []

-----------------------------------------------------------

{- 2. (10 points)
Write a function that takes a list of Orders and a list of Zones, and returns
a list of (zoneName, orderCount) pairs showing how many orders belong to each zone.
Include all given zones in the same order, even if the count is 0.
-}

ordersByZone :: [Order] -> [Zone] -> [(String, Int)]
ordersByZone orders zones = [ (zoneName z, (length [ o | o<-orders, orderZone o == z])) | z<-zones]

-- main = print (ordersByZone ordersList [zone1, zone2, zone3])        -- [("Downtown",3),("Suburbs",1),("Harbor",2)]
-- main = print (ordersByZone [order1, order4] [zone1, zone2, zone3])  -- [("Downtown",1),("Suburbs",0),("Harbor",1)]
-- main = print (ordersByZone [] [zone1, zone2])                       -- [("Downtown",0),("Suburbs",0)]

-----------------------------------------------------------

{- 3. (10 points)
Write a function that takes a Depot and a list of Couriers, and returns the names
of all couriers who belong to that depot and have at least one load strictly greater than 25 kg.
-}

heavyCouriers :: Depot -> [Courier] -> [String]
heavyCouriers dep list = [courierName courier | courier <- list, depot courier == dep, (maximum (loads courier)) > 25]

-- main = print (heavyCouriers depot1 couriersList)  -- ["Anna"]
-- main = print (heavyCouriers depot2 couriersList)  -- ["Clara"]s
-- main = print (heavyCouriers depot3 couriersList)  -- []
-- main = print (heavyCouriers depot1 [])            -- []

-----------------------------------------------------------

{- 4. (10 points)
This task has two parts (5 points each):
  a. Write a function that calculates the total load (sum of loads) of a courier.
  b. Write a function that takes a Depot and a list of Couriers, and returns only
     the couriers who belong to that depot.
-}

totalLoad :: Courier -> Int
totalLoad courier = sum (loads courier)

couriersAtDepot :: Depot -> [Courier] -> [Courier]
couriersAtDepot dep list = [ courier | courier <- list, depot courier == dep ]

-- main = print (totalLoad courier1)                                     -- 50
-- main = print (totalLoad courier3)                                     -- 70
-- main = print (map courierName (couriersAtDepot depot1 couriersList))  -- ["Anna","Bela"]
-- main = print (map courierName (couriersAtDepot depot2 couriersList))  -- ["Clara","Daniel"]
-- main = print (map courierName (couriersAtDepot depot3 couriersList))  -- []

-----------------------------------------------------------

{- 5. (10 points)
Using totalLoad and couriersAtDepot from task 4, write a function that takes a Depot
and a list of Couriers, and returns a pair (depotName, averageTotalLoad):
  1. the name of the depot,
  2. the average of the total loads of the couriers belonging to that depot.
If no couriers belong to the depot, return 0.0 as the average.
-}

depotAverageLoad :: Depot -> [Courier] -> (String, Double)
depotAverageLoad dep list = (depotName dep, if length (couriersAtDepot dep list) == 0 then 0.0 else fromIntegral (sum [totalLoad courier | courier <- list, depot courier == dep]) / fromIntegral (length (couriersAtDepot dep list)))

-- main = print (depotAverageLoad depot1 couriersList)  -- ("Central Hub",55.0)
-- main = print (depotAverageLoad depot2 couriersList)  -- ("East Hub",65.0)
-- main = print (depotAverageLoad depot3 couriersList)  -- ("West Hub",0.0)
-- main = print (depotAverageLoad depot1 [])            -- ("Central Hub",0.0)

-----------------------------------------------------------

data Tree a = Node a (Tree a) (Tree a)
            | Leaf
            deriving (Show, Eq)

mTree1 :: Tree Int
mTree1 = Node 5
           (Node 3 (Node 4 Leaf Leaf) (Node 2 Leaf Leaf))
           (Node 8 Leaf (Node 6 Leaf Leaf))

mTree2 :: Tree Int
mTree2 = Node 10
           (Node 4 (Node 1 Leaf Leaf) (Node 9 Leaf Leaf))
           (Node 2 (Node 3 Leaf Leaf) (Node 1 Leaf Leaf))

-----------------------------------------------------------

{- 6. (10 points)
Write a function that takes a Tree of integers and returns the sum of all values
on odd levels. The root is on level 1 (odd), its children on level 2 (even),
their children on level 3 (odd), and so on. Leaf contributes 0.
-}

sumOddLevels :: Tree Int -> Int
sumOddLevels t = func 1 t
  where
    func lvl Leaf = 0
    func lvl (Node x l r) = if lvl `mod` 2 /= 0 then x + func (lvl + 1) l + func (lvl + 1) r else func (lvl + 1) l + func (lvl + 1) r
    

-- main = print (sumOddLevels mTree1)              -- 17
-- main = print (sumOddLevels mTree2)              -- 24
-- main = print (sumOddLevels (Node 7 Leaf Leaf))  -- 7
-- main = print (sumOddLevels Leaf)                -- 0

-----------------------------------------------------------

{- 7. (10 points)
Write a function that takes a Tree of integer lists and returns a mirrored version of it,
where the left and right subtrees are swapped at every level and every node's list is
replaced by the sum of its elements (an empty list becomes 0).
-}

mirrorSums :: Tree [Int] -> Tree Int
mirrorSums Leaf = Leaf
mirrorSums (Node list l r) = Node (sum list) (mirrorSums r) (mirrorSums l)

-- main = print (mirrorSums (Node [1,2,3] (Node [10,5] Leaf Leaf) (Node [4] Leaf (Node [2,7] Leaf Leaf))))  -- Node 6 (Node 4 (Node 9 Leaf Leaf) Leaf) (Node 15 Leaf Leaf)
-- main = print (mirrorSums (Node [] Leaf Leaf))                                                            -- Node 0 Leaf Leaf
-- main = print (mirrorSums Leaf)                                                                           -- Leaf

-----------------------------------------------------------

{- 8. (10 points)
Given a limit n and a tree of integers, update each node as follows:
  if abs (sum of original left subtree - sum of original right subtree) > n,
    replace the node's value with -1;
  otherwise, keep the node's value unchanged.
Apply this recursively to both subtrees. Leaf stays Leaf (and has sum 0).
-}

markUnbalanced :: Int -> Tree Int -> Tree Int
markUnbalanced _ Leaf = Leaf
markUnbalanced n (Node x l r) = if abs (func l - func r) > n then Node (-1) (markUnbalanced n l) (markUnbalanced n r) else Node x (markUnbalanced n l) (markUnbalanced n r)
  where
    func Leaf = 0
    func (Node x l r) = x + (func l) + (func r)

-- main = print (markUnbalanced 5 mTree2)  -- Node (-1) (Node (-1) (Node 1 Leaf Leaf) (Node 9 Leaf Leaf)) (Node 2 (Node 3 Leaf Leaf) (Node 1 Leaf Leaf))
-- main = print (markUnbalanced 1 mTree2)  -- Node (-1) (Node (-1) (Node 1 Leaf Leaf) (Node 9 Leaf Leaf)) (Node (-1) (Node 3 Leaf Leaf) (Node 1 Leaf Leaf))
-- main = print (markUnbalanced 8 mTree2)  -- Node 10 (Node 4 (Node 1 Leaf Leaf) (Node 9 Leaf Leaf)) (Node 2 (Node 3 Leaf Leaf) (Node 1 Leaf Leaf))
-- main = print (markUnbalanced 3 Leaf)    -- Leaf

-----------------------------------------------------------

{- 9. (10 points)
This task has two parts (5 points each):
  a. Implement a custom Show instance for Courier which prints:
       "Courier <courierName> at <depotName>: load 1 = <x>kg, load 2 = <y>kg, ..."
     The loads are numbered starting from 1 and separated by ", ".
     (Do NOT add `deriving Show` to Courier.)
  b. Implement Eq instances for Order and Courier:
     - Two Orders are equal if they have the same orderID and orderTitle.
     - Two Couriers are equal if they have the same courierID and courierName.
     (Do NOT add `deriving Eq` to Order or Courier.)
-}

-- Show Courier

-- Eq Order

-- Eq Courier

-- main = print (courier1)                                -- Courier Anna at Central Hub: load 1 = 12kg, load 2 = 28kg, load 3 = 10kg
-- main = print (courier4)                                -- Courier Daniel at East Hub: load 1 = 20kg, load 2 = 20kg, load 3 = 20kg
-- main = print ((order1 == order1 { weights = [99] }))   -- True
-- main = print (not (order1 == order2))                  -- True
-- main = print ((courier1 == courier1 { loads = [1] }))  -- True
-- main = print (not (courier1 == courier2))              -- True

-----------------------------------------------------------

{- 10. (10 points)
Define an algebraic data type Parcel with three constructors:
  Letter Double                 (weight in grams)
  Box    Double Double Double   (length, width, height in cm)
  Crate  Double Int             (weight in kg, number of items)

1. Write a function shippingCost that computes the cost of a parcel:
   - Letter w       -> w * 0.5
   - Box l w h      -> (l * w * h) / 100.0
   - Crate w items  -> w * 2.0 + fromIntegral items * 15.0

2. Write a function parcelTier that classifies a parcel by its shippingCost:
   - "Cheap"     if cost < 50
   - "Medium"    if cost >= 50 and cost < 200
   - "Expensive" if cost >= 200
-}

-- Parcel

--shippingCost :: Parcel -> Double

--parcelTier :: Parcel -> String

-- main = print (shippingCost (Letter 40.0))         -- 20.0
-- main = print (shippingCost (Box 20.0 15.0 30.0))  -- 90.0
-- main = print (shippingCost (Crate 50.0 8))        -- 220.0
-- main = print (parcelTier (Letter 40.0))           -- "Cheap"
-- main = print (parcelTier (Box 10.0 20.0 25.0))    -- "Medium"
-- main = print (parcelTier (Crate 40.0 8))          -- "Expensive"
