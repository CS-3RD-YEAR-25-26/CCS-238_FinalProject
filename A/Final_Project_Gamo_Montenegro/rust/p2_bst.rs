// ======================================================================
// Program 2: Polymorphic binary search tree  (Rust, edition 2024)
// CCS 238 Final Project: ML (1973) vs Rust (2015)
// Authors: Kirk Henrich C. Gamo, Karlo Roel F. Montenegro (BSCS 4A)
//
// Build and run:  rustc --edition 2024 rust/p2_bst.rs -o p2  &&  ./p2
// Topics: Data Types and Type Systems (generics, trait bounds);
//         Names, Bindings, Scope, and Lifetime (ownership, borrowing);
//         Functional Programming
// ======================================================================

use std::cmp::Ordering;
use std::fmt::Debug;

// ---------------------------------------------------------------------
// 1. A GENERIC enum. `T` is a type parameter, like ML's 'a.
// Children are `Box<Tree<T>>`: an owning heap pointer, needed because a
// recursive enum stored inline would have infinite size (ML needs no Box).
// ---------------------------------------------------------------------
enum Tree<T> {
    Leaf,
    Node(Box<Tree<T>>, T, Box<Tree<T>>),
}

use Tree::{Leaf, Node};

// ---------------------------------------------------------------------
// 2. Methods in an `impl` block with a TRAIT BOUND.
//
// `impl<T: Ord>` says: these methods exist for any T that implements the
// `Ord` trait (a total order). This plays the role of ML's explicit `cmp`
// argument: the compiler finds the comparison through the trait, and
// MONOMORPHIZES the code: it compiles a separate copy for Tree<i32> and
// for Tree<&str>, so there is no runtime cost for the generality.
// ---------------------------------------------------------------------
impl<T: Ord> Tree<T> {
    // `fn insert(self, x: T) -> Tree<T>` takes the tree BY VALUE: ownership
    // of the old tree MOVES into insert, and a new tree is returned. This
    // mirrors ML's functional style, but unlike ML the caller can no longer
    // use the old tree afterwards (the compiler rejects it: "use of moved
    // value"). No nodes are copied; they are moved into the result.
    fn insert(self, x: T) -> Tree<T> {
        match self {
            Leaf => Node(Box::new(Leaf), x, Box::new(Leaf)),
            // `x.cmp(&v)` comes from the Ord trait and returns
            // Ordering::Less | Equal | Greater, like ML's `order`.
            Node(l, v, r) => match x.cmp(&v) {
                // `*l` moves the Tree out of its Box so we can call
                // insert(self) on it; the result is boxed again.
                Ordering::Less => Node(Box::new((*l).insert(x)), v, r),
                Ordering::Greater => Node(l, v, Box::new((*r).insert(x))),
                Ordering::Equal => Node(l, v, r), // duplicate: rebuild unchanged
            },
        }
    }

    // `&self` BORROWS the tree read-only; `x: &T` borrows the key.
    fn member(&self, x: &T) -> bool {
        match self {
            Leaf => false,
            Node(l, v, r) => match x.cmp(v) {
                Ordering::Less => l.member(x),
                Ordering::Greater => r.member(x),
                Ordering::Equal => true,
            },
        }
    }

    // Returns references INTO the tree (`Vec<&T>`), so no element is copied.
    // The hidden LIFETIME (elided by the compiler) is: the references are
    // valid only as long as the borrow of `self`. Written out in full:
    //     fn inorder<'a>(&'a self) -> Vec<&'a T>
    fn inorder(&self) -> Vec<&T> {
        match self {
            Leaf => Vec::new(),
            Node(l, v, r) => {
                // `let mut` is needed because Vec is changed with extend/push.
                // Bindings are immutable by default, as in ML.
                let mut out = l.inorder();
                out.push(v);
                out.extend(r.inorder());
                out
            }
        }
    }

    fn height(&self) -> usize {
        match self {
            Leaf => 0,
            Node(l, _, r) => 1 + l.height().max(r.height()),
        }
    }

    // Build a tree from any iterable. `fold` threads the tree through,
    // moving it into each insert call and taking the result back.
    fn from_iter<I: IntoIterator<Item = T>>(items: I) -> Tree<T> {
        items.into_iter().fold(Leaf, |t, x| t.insert(x))
    }
}

// A generic printing helper: the `Debug` bound lets `{:?}` print any T.
// For &str, Debug prints the quotes: ["apple", "fig", ...].
fn print_tree_report<T: Ord + Debug>(title: &str, t: &Tree<T>, yes: T, no: T) {
    println!("{}", title);
    println!("  inorder:   {:?}", t.inorder());
    println!("  height:    {}", t.height());
    println!("  member {:?}: {}", yes, t.member(&yes));
    println!("  member {:?}: {}", no, t.member(&no));
}

fn main() {
    // The element types (i32 and &str) are INFERRED from the literals.
    let int_tree = Tree::from_iter([50, 30, 70, 20, 40, 60, 80, 30]);
    let str_tree = Tree::from_iter(["pear", "apple", "fig", "kiwi", "apple"]);

    print_tree_report("Integer tree", &int_tree, 60, 65);
    print_tree_report("String tree", &str_tree, "fig", "plum");

    // Ownership demo (contrast with ML's persistence demo):
    // `int_tree.insert(65)` MOVES int_tree into insert. After this line,
    // any use of `int_tree` is a compile-time error (E0382: borrow of moved
    // value). To keep both trees, T would need Clone and we would copy the
    // whole tree first, or use shared pointers (Rc) instead of Box.
    let bigger = int_tree.insert(65);
    println!("Ownership");
    println!("  after insert 65, new tree: {:?}", bigger.inorder());
    println!("  old tree: moved into insert, no longer accessible");
}
