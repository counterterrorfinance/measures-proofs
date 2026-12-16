module

public import SepLogic.Public

@[expose] public section

namespace Mir

open Rust2Lean.Public

-- Use these names with `Vocab` to state reusable properties.
-- Named handles make no correctness claim about their functions.
def Fn.«core::ptr::non_null::NonNull::<[u8]>::cast::<u8>» : RustFn := { name := "core::ptr::non_null::NonNull::<[u8]>::cast::<u8>", id := (99238242845032354255799637531421640704 : Int) }
def Fn.«alloc::raw_vec::RawVecInner::ptr::<i64>» : RustFn := { name := "alloc::raw_vec::RawVecInner::ptr::<i64>", id := (73421961018521486682551256034950533248 : Int) }
def Fn.«measures_core::out_after_listing» : RustFn := { name := "measures_core::out_after_listing", id := (23614379181974952458489006555359135360 : Int) }
def Fn.«alloc::alloc::Global::alloc_impl» : RustFn := { name := "alloc::alloc::Global::alloc_impl", id := (164807375584925774341337201480403751296 : Int) }
def Fn.«<core::result::Result<core::ptr::non_null::NonNull<[u8]>, core::alloc::AllocError> as core::ops::try_trait::FromResidual<core::result::Result<core::convert::Infallible, core::alloc::AllocError>>>::from_residual» : RustFn := { name := "<core::result::Result<core::ptr::non_null::NonNull<[u8]>, core::alloc::AllocError> as core::ops::try_trait::FromResidual<core::result::Result<core::convert::Infallible, core::alloc::AllocError>>>::from_residual", id := (67299602161685278136637590312515869056 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const measures_core::Addr>::addr» : RustFn := { name := "core::ptr::const_ptr::<impl *const measures_core::Addr>::addr", id := (77877470509491369671731795655718904704 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::out_before::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::out_before::{closure#0}}>", id := (112735082633786190452138489986833267008 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_core::entry_flow::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_core::entry_flow::{closure#0}}>", id := (124116503465557294601123423106663734080 : Int) }
def Fn.«core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[measures_core::WalletInput<'_>]>::into_iter» : RustFn := { name := "core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[measures_core::WalletInput<'_>]>::into_iter", id := (158009422156317228546836701006515483328 : Int) }
def Fn.«alloc::collections::TryReserveError::kind» : RustFn := { name := "alloc::collections::TryReserveError::kind", id := (20541226625182706522677544890877816256 : Int) }
def Fn.«measures_core::excluded_count» : RustFn := { name := "measures_core::excluded_count", id := (101646122113122184558965234001159921088 : Int) }
def Fn.«core::num::<impl u128>::saturating_add» : RustFn := { name := "core::num::<impl u128>::saturating_add", id := (51307866143739807416006888394262755616 : Int) }
def Fn.«measures_core::wallet_flow» : RustFn := { name := "measures_core::wallet_flow", id := (90940519040503884457293576398314360480 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::balance_at::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::balance_at::{closure#0}}> - shim(None)", id := (44829570300178579890766711859924738464 : Int) }
def Fn.«measures_core::intra_in_all::{closure#0}::{closure#0}» : RustFn := { name := "measures_core::intra_in_all::{closure#0}::{closure#0}", id := (16321759684350599283288523125878362528 : Int) }
def Fn.«<alloc::alloc::Global as core::alloc::Allocator>::allocate» : RustFn := { name := "<alloc::alloc::Global as core::alloc::Allocator>::allocate", id := (87277480887329993840565903213696023136 : Int) }
def Fn.«measures_core::out_before» : RustFn := { name := "measures_core::out_before", id := (116768812384416377653986881307052310240 : Int) }
def Fn.«core::ptr::without_provenance_mut::<i64>» : RustFn := { name := "core::ptr::without_provenance_mut::<i64>", id := (90874846622917679902846361094704789520 : Int) }
def Fn.«measures_harness::p6_sum_intra_in::{closure#0}» : RustFn := { name := "measures_harness::p6_sum_intra_in::{closure#0}", id := (70907874982555512895671533659648179216 : Int) }
def Fn.«alloc::alloc::dealloc_nonnull» : RustFn := { name := "alloc::alloc::dealloc_nonnull", id := (60611964604383466812351696558917589520 : Int) }
def Fn.«measures_core::entry_total_out» : RustFn := { name := "measures_core::entry_total_out", id := (131678830498931121293893839962681748752 : Int) }
def Fn.«<core::option::Option<usize> as core::cmp::PartialEq>::eq» : RustFn := { name := "<core::option::Option<usize> as core::cmp::PartialEq>::eq", id := (66531818861242372984863496914520376464 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const measures_core::Transfer>::addr» : RustFn := { name := "core::ptr::const_ptr::<impl *const measures_core::Transfer>::addr", id := (98234390359524399141250355530658431824 : Int) }
def Fn.«measures_harness::p7_sum_total_out» : RustFn := { name := "measures_harness::p7_sum_total_out", id := (75671611132546256037527655638664170320 : Int) }
def Fn.«<alloc::raw_vec::RawVec<i64> as core::ops::drop::Drop>::drop» : RustFn := { name := "<alloc::raw_vec::RawVec<i64> as core::ops::drop::Drop>::drop", id := (160552562660596109950976554075028271568 : Int) }
def Fn.«<measures_core::Direction as core::cmp::PartialEq>::ne» : RustFn := { name := "<measures_core::Direction as core::cmp::PartialEq>::ne", id := (50653094263522297386971727365975439824 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const u8>::cast::<()>» : RustFn := { name := "core::ptr::const_ptr::<impl *const u8>::cast::<()>", id := (85806349675675999533783620181194094896 : Int) }
def Fn.«measures_core::at_or_zero» : RustFn := { name := "measures_core::at_or_zero", id := (8789367070187401310489392477976719536 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::total_in::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::total_in::{closure#0}}> - shim(None)", id := (96391776942158494205679164404221901488 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_entered::{closure#0}::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_entered::{closure#0}::{closure#0}}> - shim(None)", id := (80227606118748393549183431753227679408 : Int) }
def Fn.«<alloc::alloc::Global as core::alloc::Allocator>::grow» : RustFn := { name := "<alloc::alloc::Global as core::alloc::Allocator>::grow", id := (124938758339146581479623254023342622832 : Int) }
def Fn.«core::num::<impl i128>::checked_div_euclid» : RustFn := { name := "core::num::<impl i128>::checked_div_euclid", id := (32342890121720917292987062468518442224 : Int) }
def Fn.«<core::ptr::unique::Unique<u8> as core::convert::Into<core::ptr::non_null::NonNull<u8>>>::into» : RustFn := { name := "<core::ptr::unique::Unique<u8> as core::convert::Into<core::ptr::non_null::NonNull<u8>>>::into", id := (60163505039879331952133166377184958960 : Int) }
def Fn.«<__rust_realloc>» : RustFn := { name := "<__rust_realloc>", id := (102490378297003415338733830920205049840 : Int) }
def Fn.«<core::ptr::unique::Unique<u8> as core::convert::From<core::ptr::non_null::NonNull<u8>>>::from» : RustFn := { name := "<core::ptr::unique::Unique<u8> as core::convert::From<core::ptr::non_null::NonNull<u8>>>::from", id := (50212974113893563629919605603390865672 : Int) }
def Fn.«core::option::Option::<measures_core::Exclusion>::is_none» : RustFn := { name := "core::option::Option::<measures_core::Exclusion>::is_none", id := (89619304215029819994444763272323865864 : Int) }
def Fn.«core::panicking::panic_nounwind» : RustFn := { name := "core::panicking::panic_nounwind", id := (54616894521396027205455014187216700552 : Int) }
def Fn.«core::ptr::non_null::NonNull::<u8>::cast::<i64>» : RustFn := { name := "core::ptr::non_null::NonNull::<u8>::cast::<i64>", id := (94145622132862534078174347939071601800 : Int) }
def Fn.«alloc::alloc::alloc» : RustFn := { name := "alloc::alloc::alloc", id := (34634093775033143751450310176170290056 : Int) }
def Fn.«<core::slice::iter::Iter<'_, i64> as core::iter::traits::iterator::Iterator>::next» : RustFn := { name := "<core::slice::iter::Iter<'_, i64> as core::iter::traits::iterator::Iterator>::next", id := (99070081611789793315229309343074003784 : Int) }
def Fn.«core::str::<impl str>::as_bytes» : RustFn := { name := "core::str::<impl str>::as_bytes", id := (135862955628691765269839677187441824200 : Int) }
def Fn.«core::panicking::panic_nounwind_fmt» : RustFn := { name := "core::panicking::panic_nounwind_fmt", id := (33814097529635159055192889394712690632 : Int) }
def Fn.«core::slice::iter::Iter::<'_, measures_core::Addr>::new» : RustFn := { name := "core::slice::iter::Iter::<'_, measures_core::Addr>::new", id := (155154762066530507487243672865924532008 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::outside_out::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::outside_out::{closure#0}}> - shim(None)", id := (42369369601694850250442464960868368168 : Int) }
def Fn.«measures_core::intra_in::{closure#0}» : RustFn := { name := "measures_core::intra_in::{closure#0}", id := (54512024530209601473654935210242957480 : Int) }
def Fn.«core::num::<impl u128>::checked_rem» : RustFn := { name := "core::num::<impl u128>::checked_rem", id := (23432584419351504500428261180187719592 : Int) }
def Fn.«alloc::alloc::Global::deallocate_impl_runtime» : RustFn := { name := "alloc::alloc::Global::deallocate_impl_runtime", id := (150563072418975691512704672437836746664 : Int) }
def Fn.«core::ptr::without_provenance_mut::<(measures_core::Addr, measures_core::Service)>» : RustFn := { name := "core::ptr::without_provenance_mut::<(measures_core::Addr, measures_core::Service)>", id := (66122953987211087698429613735008141224 : Int) }
def Fn.«core::num::<impl i32>::unsigned_abs» : RustFn := { name := "core::num::<impl i32>::unsigned_abs", id := (102222406169795574468281161822549124328 : Int) }
def Fn.«<measures_core::Exclusion as core::cmp::PartialEq>::eq» : RustFn := { name := "<measures_core::Exclusion as core::cmp::PartialEq>::eq", id := (51507087633235244848112332331148235240 : Int) }
def Fn.«<core::result::Result<core::ptr::non_null::NonNull<[u8]>, alloc::collections::TryReserveError> as core::ops::try_trait::FromResidual<core::result::Result<core::convert::Infallible, alloc::collections::TryReserveError>>>::from_residual» : RustFn := { name := "<core::result::Result<core::ptr::non_null::NonNull<[u8]>, alloc::collections::TryReserveError> as core::ops::try_trait::FromResidual<core::result::Result<core::convert::Infallible, alloc::collections::TryReserveError>>>::from_residual", id := (19090150048025128833358801617692517864 : Int) }
def Fn.«measures_harness::p4_total_in_outside::{closure#0}» : RustFn := { name := "measures_harness::p4_total_in_outside::{closure#0}", id := (53916940975484112316735245267275787240 : Int) }
def Fn.«measures_core::intra_in_all» : RustFn := { name := "measures_core::intra_in_all", id := (72196109528656080969738638544937903256 : Int) }
def Fn.«<core::result::Result<core::ptr::non_null::NonNull<u8>, core::alloc::AllocError> as core::ops::try_trait::Try>::branch» : RustFn := { name := "<core::result::Result<core::ptr::non_null::NonNull<u8>, core::alloc::AllocError> as core::ops::try_trait::Try>::branch", id := (145164845381815105349036901571294263960 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::Transfer]>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::Transfer]>::as_ptr", id := (77518990471909179480400915322250238872 : Int) }
def Fn.«measures_core::entry_flow::{closure#1}» : RustFn := { name := "measures_core::entry_flow::{closure#1}", id := (120058228188484449929708976071997999448 : Int) }
def Fn.«core::alloc::layout::Layout::from_size_align_unchecked» : RustFn := { name := "core::alloc::layout::Layout::from_size_align_unchecked", id := (60075361146232409778180449629670249304 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut measures_core::WalletInput<'_>>::cast_const» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut measures_core::WalletInput<'_>>::cast_const", id := (165355261252348419927957054074135033560 : Int) }
def Fn.«<core::ptr::non_null::NonNull<measures_core::Event> as core::cmp::PartialEq>::eq» : RustFn := { name := "<core::ptr::non_null::NonNull<measures_core::Event> as core::cmp::PartialEq>::eq", id := (4194471630948105840106736644650543064 : Int) }
def Fn.«measures_core::median» : RustFn := { name := "measures_core::median", id := (98258136994272730840324935509637627960 : Int) }
def Fn.«<core::result::Result<(), alloc::collections::TryReserveError> as core::ops::try_trait::FromResidual<core::result::Result<core::convert::Infallible, alloc::collections::TryReserveError>>>::from_residual» : RustFn := { name := "<core::result::Result<(), alloc::collections::TryReserveError> as core::ops::try_trait::FromResidual<core::result::Result<core::convert::Infallible, alloc::collections::TryReserveError>>>::from_residual", id := (51640390318124811458294326216992055096 : Int) }
def Fn.«<alloc::collections::TryReserveErrorKind as core::clone::Clone>::clone» : RustFn := { name := "<alloc::collections::TryReserveErrorKind as core::clone::Clone>::clone", id := (25628854885941253920699310212721884344 : Int) }
def Fn.«core::alloc::layout::Layout::align» : RustFn := { name := "core::alloc::layout::Layout::align", id := (31668877089313240262723817256955558584 : Int) }
def Fn.«core::num::<impl usize>::unchecked_sub::precondition_check» : RustFn := { name := "core::num::<impl usize>::unchecked_sub::precondition_check", id := (142539980468517454941424672736638175352 : Int) }
def Fn.«core::panicking::panic_nounwind_fmt::runtime» : RustFn := { name := "core::panicking::panic_nounwind_fmt::runtime", id := (133722189681471649207704341082643487352 : Int) }
def Fn.«core::ptr::without_provenance::<measures_core::WalletInput<'_>>» : RustFn := { name := "core::ptr::without_provenance::<measures_core::WalletInput<'_>>", id := (13506720738061610522473468014928587128 : Int) }
def Fn.«measures_core::entry_total_out::{closure#0}::{closure#0}» : RustFn := { name := "measures_core::entry_total_out::{closure#0}::{closure#0}", id := (169195222128644297115463390532084581240 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[(measures_core::Addr, measures_core::Service)]>::from_ref» : RustFn := { name := "core::ptr::non_null::NonNull::<[(measures_core::Addr, measures_core::Service)]>::from_ref", id := (55243471578940919913800167932736898552 : Int) }
def Fn.«measures_core::to_signed» : RustFn := { name := "measures_core::to_signed", id := (129524670769367554355894206659800492036 : Int) }
def Fn.«measures_core::is_in» : RustFn := { name := "measures_core::is_in", id := (91092522428648078290227033933767185668 : Int) }
def Fn.«core::alloc::layout::Layout::alignment» : RustFn := { name := "core::alloc::layout::Layout::alignment", id := (94861500813644920035535868153770049668 : Int) }
def Fn.«measures_core::in_cluster» : RustFn := { name := "measures_core::in_cluster", id := (125266201840917023705237040190969750660 : Int) }
def Fn.«measures_core::well_formed» : RustFn := { name := "measures_core::well_formed", id := (27623220010359138620232983507414533508 : Int) }
def Fn.«core::ptr::without_provenance_mut::<measures_core::Event>» : RustFn := { name := "core::ptr::without_provenance_mut::<measures_core::Event>", id := (76218798905588268018513856964238211268 : Int) }
def Fn.«core::alloc::layout::Layout::size_rounded_up_to_custom_alignment» : RustFn := { name := "core::alloc::layout::Layout::size_rounded_up_to_custom_alignment", id := (78444731423245667198682033251408923844 : Int) }
def Fn.«measures_core::label_of» : RustFn := { name := "measures_core::label_of", id := (115467884806176006508840345080763474628 : Int) }
def Fn.«<measures_core::Asset as core::cmp::PartialEq>::eq» : RustFn := { name := "<measures_core::Asset as core::cmp::PartialEq>::eq", id := (58468320614715351684694810597210089156 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::flow_of::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::flow_of::{closure#0}}> - shim(None)", id := (98843836130775372511089033519776265156 : Int) }
def Fn.«core::cmp::max::<usize>» : RustFn := { name := "core::cmp::max::<usize>", id := (28613413891198933075725029369776406564 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut measures_core::Transfer>::cast_const» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut measures_core::Transfer>::cast_const", id := (138967751954812250262056655419835225764 : Int) }
def Fn.«core::ptr::write::<i64>» : RustFn := { name := "core::ptr::write::<i64>", id := (93607373555922555059084963717495218276 : Int) }
def Fn.«core::slice::iter::Iter::<'_, measures_core::Transfer>::new» : RustFn := { name := "core::slice::iter::Iter::<'_, measures_core::Transfer>::new", id := (38376200429937155649245440323266570852 : Int) }
def Fn.«alloc::raw_vec::capacity_overflow» : RustFn := { name := "alloc::raw_vec::capacity_overflow", id := (37924731755275480845503900657684333412 : Int) }
def Fn.«measures_harness::p6_sum_intra_in» : RustFn := { name := "measures_harness::p6_sum_intra_in", id := (10627829213228798913872725043461367012 : Int) }
def Fn.«core::alloc::layout::Layout::from_size_alignment_unchecked» : RustFn := { name := "core::alloc::layout::Layout::from_size_alignment_unchecked", id := (152794611810323303542284520817171938532 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::entry_total_out::{closure#0}::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::entry_total_out::{closure#0}::{closure#0}}>", id := (137020789581078023659052527223359124964 : Int) }
def Fn.«core::mem::alignment::Alignment::as_usize» : RustFn := { name := "core::mem::alignment::Alignment::as_usize", id := (59581517247774911149849132548274225124 : Int) }
def Fn.«core::ptr::non_null::NonNull::<i64>::as_ref::<'_>» : RustFn := { name := "core::ptr::non_null::NonNull::<i64>::as_ref::<'_>", id := (34495381610552931249520715574615938580 : Int) }
def Fn.«measures_core::entry_flow::{closure#1}::{closure#0}» : RustFn := { name := "measures_core::entry_flow::{closure#1}::{closure#0}", id := (14887435214519125176567633765870037268 : Int) }
def Fn.«<core::ptr::non_null::NonNull<i64> as core::cmp::PartialEq>::eq» : RustFn := { name := "<core::ptr::non_null::NonNull<i64> as core::cmp::PartialEq>::eq", id := (29630514768925256535620561427473016980 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::Addr]>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::Addr]>::as_ptr", id := (43444687653332502963846088841329351572 : Int) }
def Fn.«core::option::Option::<core::ptr::non_null::NonNull<u8>>::ok_or::<core::alloc::AllocError>» : RustFn := { name := "core::option::Option::<core::ptr::non_null::NonNull<u8>>::ok_or::<core::alloc::AllocError>", id := (26613978763423548761251352178278046292 : Int) }
def Fn.«measures_core::intra_in_all::{closure#0}» : RustFn := { name := "measures_core::intra_in_all::{closure#0}", id := (64001029412167590646749721475029333844 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut measures_core::Addr>::cast_const» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut measures_core::Addr>::cast_const", id := (65217426520798330737800198732517458644 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut u8>::is_null» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut u8>::is_null", id := (43637972275895970507440028514865897012 : Int) }
def Fn.«core::cmp::impls::<impl core::cmp::PartialEq for u128>::eq» : RustFn := { name := "core::cmp::impls::<impl core::cmp::PartialEq for u128>::eq", id := (55583451295097637521563802480198130100 : Int) }
def Fn.«alloc::raw_vec::RawVec::<i64>::new» : RustFn := { name := "alloc::raw_vec::RawVec::<i64>::new", id := (128076771138013845142659245563253108 : Int) }
def Fn.«measures_core::count_rows::<{closure@measures_core::entry_flow::{closure#0}::{closure#0}}>» : RustFn := { name := "measures_core::count_rows::<{closure@measures_core::entry_flow::{closure#0}::{closure#0}}>", id := (144748916365190706952928342730111874420 : Int) }
def Fn.«measures_core::net::<{closure@measures_harness::p3_net_from::{closure#0}}>» : RustFn := { name := "measures_core::net::<{closure@measures_harness::p3_net_from::{closure#0}}>", id := (85023985503633003691739203708505726324 : Int) }
def Fn.«measures_core::count_rows::<{closure@measures_core::flow_of::{closure#1}}>» : RustFn := { name := "measures_core::count_rows::<{closure@measures_core::flow_of::{closure#1}}>", id := (146503359156561087080722069546066082676 : Int) }
def Fn.«core::num::<impl usize>::checked_mul» : RustFn := { name := "core::num::<impl usize>::checked_mul", id := (111170905657226128101891298548567285620 : Int) }
def Fn.«core::num::nonzero::NonZero::<usize>::get» : RustFn := { name := "core::num::nonzero::NonZero::<usize>::get", id := (123442226482318169613835784102730183412 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const u8>::is_null» : RustFn := { name := "core::ptr::const_ptr::<impl *const u8>::is_null", id := (18059266022753166056226570037748697844 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_core::entry_total_in::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_core::entry_total_in::{closure#0}}>", id := (111052929257264390840631932274733555444 : Int) }
def Fn.«measures_core::excluded_count::{closure#0}» : RustFn := { name := "measures_core::excluded_count::{closure#0}", id := (40378354914361023202732205452360879116 : Int) }
def Fn.«<alloc::vec::Vec<i64> as core::ops::deref::Deref>::deref» : RustFn := { name := "<alloc::vec::Vec<i64> as core::ops::deref::Deref>::deref", id := (17400704437869208853311114313486976652 : Int) }
def Fn.«measures_core::intra_in» : RustFn := { name := "measures_core::intra_in", id := (59837981132424132677390588305768093068 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_balance_now::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_balance_now::{closure#0}}> - shim(None)", id := (53013906577507920617218793445100455820 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const measures_core::WalletInput<'_>>::addr» : RustFn := { name := "core::ptr::const_ptr::<impl *const measures_core::WalletInput<'_>>::addr", id := (32507109623410839889303123919361974348 : Int) }
def Fn.«measures_harness::p4_total_in_outside» : RustFn := { name := "measures_harness::p4_total_in_outside", id := (155533075250503064719056402520254204364 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_harness::p6_sum_total_in::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_harness::p6_sum_total_in::{closure#0}}> - shim(None)", id := (13155963210611444661981605888060261548 : Int) }
def Fn.«measures_core::out_before::{closure#0}» : RustFn := { name := "measures_core::out_before::{closure#0}", id := (50538002732804338572255806706839541420 : Int) }
def Fn.«core::num::<impl i128>::saturating_add» : RustFn := { name := "core::num::<impl i128>::saturating_add", id := (147618256463336242216880506792150705068 : Int) }
def Fn.«core::ptr::non_null::NonNull::<(measures_core::Addr, measures_core::Service)>::as_ref::<'_>» : RustFn := { name := "core::ptr::non_null::NonNull::<(measures_core::Addr, measures_core::Service)>::as_ref::<'_>", id := (94017984103127564535961827054985309100 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::Event]>::cast::<measures_core::Event>» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::Event]>::cast::<measures_core::Event>", id := (37497231389074040643535912098075959212 : Int) }
def Fn.«alloc::raw_vec::RawVec::<i64>::ptr» : RustFn := { name := "alloc::raw_vec::RawVec::<i64>::ptr", id := (125678171013820523563246917754490988 : Int) }
def Fn.«measures_core::total::<{closure@measures_harness::p4_total_in_outside::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_harness::p4_total_in_outside::{closure#0}}>", id := (161146773366450373715968495352447356140 : Int) }
def Fn.«measures_core::days_listing_to_freeze» : RustFn := { name := "measures_core::days_listing_to_freeze", id := (36838842365614421397541260919805780716 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_entered::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_entered::{closure#0}}> - shim(None)", id := (28365685620530213159418345331959964140 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::Event>::as_ref::<'_>» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::Event>::as_ref::<'_>", id := (44467832749091523646815474955803473180 : Int) }
def Fn.«core::option::Option::<u64>::is_some» : RustFn := { name := "core::option::Option::<u64>::is_some", id := (157842972498942193542577540610667879068 : Int) }
def Fn.«core::slice::<impl [u8]>::len» : RustFn := { name := "core::slice::<impl [u8]>::len", id := (160574279778018090677650161301335860124 : Int) }
def Fn.«core::ptr::metadata::from_raw_parts_mut::<[i64], i64>» : RustFn := { name := "core::ptr::metadata::from_raw_parts_mut::<[i64], i64>", id := (150908188814788270243369937292941908572 : Int) }
def Fn.«<core::slice::iter::Iter<'_, (measures_core::Addr, measures_core::Service)> as core::iter::traits::iterator::Iterator>::next» : RustFn := { name := "<core::slice::iter::Iter<'_, (measures_core::Addr, measures_core::Service)> as core::iter::traits::iterator::Iterator>::next", id := (127208855317425378160943299640167405916 : Int) }
def Fn.«core::num::<impl usize>::unchecked_mul::precondition_check» : RustFn := { name := "core::num::<impl usize>::unchecked_mul::precondition_check", id := (6506630981931673764481189814745289564 : Int) }
def Fn.«core::panicking::panic_const::panic_const_rem_by_zero» : RustFn := { name := "core::panicking::panic_const::panic_const_rem_by_zero", id := (154309800087822878633117989534203528668 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::intra_in::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::intra_in::{closure#0}}>", id := (14112649155936243748478125872611808572 : Int) }
def Fn.«measures_harness::p7_sum_total_out::{closure#0}» : RustFn := { name := "measures_harness::p7_sum_total_out::{closure#0}", id := (158983559758400681652441721671339429180 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_harness::p7_sum_intra_out::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_harness::p7_sum_intra_out::{closure#0}}> - shim(None)", id := (13916068912934289657100313070026852540 : Int) }
def Fn.«core::ptr::drop_in_place::<usize> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<usize> - shim(None)", id := (63225577875216344375631154633530919612 : Int) }
def Fn.«<core::ptr::non_null::NonNull<(measures_core::Addr, measures_core::Service)> as core::cmp::PartialEq>::eq» : RustFn := { name := "<core::ptr::non_null::NonNull<(measures_core::Addr, measures_core::Service)> as core::cmp::PartialEq>::eq", id := (60228912921323550398050341317340596668 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[i64]>::from_ref» : RustFn := { name := "core::ptr::non_null::NonNull::<[i64]>::from_ref", id := (2284407291472085180104072458411099068 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::outside_out::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::outside_out::{closure#0}}>", id := (920610904015319762127566931125923772 : Int) }
def Fn.«<model of __rust_no_alloc_shim_is_unstable_v2 at unsafe fn()>» : RustFn := { name := "<model of __rust_no_alloc_shim_is_unstable_v2 at unsafe fn()>", id := (15413878480066720908894823864829448572 : Int) }
def Fn.«core::ptr::metadata::from_raw_parts_mut::<[u8], u8>» : RustFn := { name := "core::ptr::metadata::from_raw_parts_mut::<[u8], u8>", id := (96698231248731830165964804538673228668 : Int) }
def Fn.«measures_core::entry_total_out::{closure#0}» : RustFn := { name := "measures_core::entry_total_out::{closure#0}", id := (3599665706562666870573028372910858748 : Int) }
def Fn.«alloc::raw_vec::RawVecInner::grow_amortized» : RustFn := { name := "alloc::raw_vec::RawVecInner::grow_amortized", id := (132460302236269960865344318498394869756 : Int) }
def Fn.«core::slice::<impl [measures_core::Transfer]>::iter» : RustFn := { name := "core::slice::<impl [measures_core::Transfer]>::iter", id := (81876648524736379782500299190805458690 : Int) }
def Fn.«measures_core::entry_balance_now::{closure#0}» : RustFn := { name := "measures_core::entry_balance_now::{closure#0}", id := (69865830437424397494280417569335412098 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut measures_core::Transfer>::add» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut measures_core::Transfer>::add", id := (124548032394208967280322272356632839746 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const i64>::cast::<()>» : RustFn := { name := "core::ptr::const_ptr::<impl *const i64>::cast::<()>", id := (27125455761261703669277668108912943426 : Int) }
def Fn.«measures_core::flow_of::{closure#0}» : RustFn := { name := "measures_core::flow_of::{closure#0}", id := (99324068016536863069499861159637206338 : Int) }
def Fn.«measures_core::balance_at::{closure#0}» : RustFn := { name := "measures_core::balance_at::{closure#0}", id := (108097281451633401112356364620253041314 : Int) }
def Fn.«core::ptr::unique::Unique::<i64>::as_non_null_ptr» : RustFn := { name := "core::ptr::unique::Unique::<i64>::as_non_null_ptr", id := (59855528046249764230348013128011069858 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_core::intra_out_all::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_core::intra_out_all::{closure#0}}>", id := (137559023075815212883622226448687304034 : Int) }
def Fn.«core::ptr::without_provenance::<measures_core::Addr>» : RustFn := { name := "core::ptr::without_provenance::<measures_core::Addr>", id := (157584997634887037010823759236525557474 : Int) }
def Fn.«core::panic::panic_info::PanicInfo::<'_>::new» : RustFn := { name := "core::panic::panic_info::PanicInfo::<'_>::new", id := (40651619998326049364445149924991951378 : Int) }
def Fn.«<core::slice::iter::Iter<'_, i64> as core::iter::traits::collect::IntoIterator>::into_iter» : RustFn := { name := "<core::slice::iter::Iter<'_, i64> as core::iter::traits::collect::IntoIterator>::into_iter", id := (120312487291143389182158868761477435666 : Int) }
def Fn.«alloc::alloc::realloc_nonnull» : RustFn := { name := "alloc::alloc::realloc_nonnull", id := (76850572136887045609486333280758021906 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::total_in::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::total_in::{closure#0}}>", id := (101559909063291734834832043993022925458 : Int) }
def Fn.«core::alloc::layout::Layout::is_size_alignment_valid» : RustFn := { name := "core::alloc::layout::Layout::is_size_alignment_valid", id := (148782143057527706842502214440189647762 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_core::entry_out_before_freeze::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_core::entry_out_before_freeze::{closure#0}}>", id := (45018748807053300126753098930625334354 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const measures_core::Event>::cast::<()>» : RustFn := { name := "core::ptr::const_ptr::<impl *const measures_core::Event>::cast::<()>", id := (93914682540592050181134129736176085330 : Int) }
def Fn.«core::mem::alignment::Alignment::as_nonzero_usize» : RustFn := { name := "core::mem::alignment::Alignment::as_nonzero_usize", id := (149046501479292360594221775579342982610 : Int) }
def Fn.«<core::result::Result<core::ptr::non_null::NonNull<[u8]>, core::alloc::AllocError> as core::ops::try_trait::Try>::branch» : RustFn := { name := "<core::result::Result<core::ptr::non_null::NonNull<[u8]>, core::alloc::AllocError> as core::ops::try_trait::Try>::branch", id := (142766051734435035356288171275977344562 : Int) }
def Fn.«core::num::<impl u128>::checked_mul» : RustFn := { name := "core::num::<impl u128>::checked_mul", id := (23429884298195247566452777566007312690 : Int) }
def Fn.«measures_core::destroyed_where::<{closure@measures_harness::p3_destroyed_between::{closure#0}}>» : RustFn := { name := "measures_core::destroyed_where::<{closure@measures_harness::p3_destroyed_between::{closure#0}}>", id := (132298053412070192897078501275195857714 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut measures_core::Addr>::add» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut measures_core::Addr>::add", id := (22611408538024234658577126981677347762 : Int) }
def Fn.«core::slice::<impl [measures_core::Addr]>::iter» : RustFn := { name := "core::slice::<impl [measures_core::Addr]>::iter", id := (22272177365671531376811008337939221426 : Int) }
def Fn.«alloc::raw_vec::RawVecInner::finish_grow» : RustFn := { name := "alloc::raw_vec::RawVecInner::finish_grow", id := (92202668128119958317019147355554575602 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_harness::p6_sum_intra_in::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_harness::p6_sum_intra_in::{closure#0}}> - shim(None)", id := (105289089571702466419627688462727302386 : Int) }
def Fn.«core::cmp::impls::<impl core::cmp::PartialEq for usize>::eq» : RustFn := { name := "core::cmp::impls::<impl core::cmp::PartialEq for usize>::eq", id := (134838376698993026587008322183018697994 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::out_before::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::out_before::{closure#0}}> - shim(None)", id := (64867978654323523803960347299501199498 : Int) }
def Fn.«core::option::Option::<measures_core::Exclusion>::is_some» : RustFn := { name := "core::option::Option::<measures_core::Exclusion>::is_some", id := (89805581193650522574005854078668889994 : Int) }
def Fn.«core::ptr::non_null::NonNull::<u8>::without_provenance» : RustFn := { name := "core::ptr::non_null::NonNull::<u8>::without_provenance", id := (139759562746929527853293564633940975690 : Int) }
def Fn.«core::panic::location::Location::<'_>::caller» : RustFn := { name := "core::panic::location::Location::<'_>::caller", id := (163298049874805964782295420228161023946 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::WalletInput<'_>>::add» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::WalletInput<'_>>::add", id := (6955693796136492257784642634189639722 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[i64]>::cast::<i64>» : RustFn := { name := "core::ptr::non_null::NonNull::<[i64]>::cast::<i64>", id := (165754170349051113760513931720543794218 : Int) }
def Fn.«core::ptr::write_bytes::precondition_check» : RustFn := { name := "core::ptr::write_bytes::precondition_check", id := (65736882780299493928090108771748895274 : Int) }
def Fn.«core::num::<impl usize>::abs_diff» : RustFn := { name := "core::num::<impl usize>::abs_diff", id := (15634300013293159378106055688451370922 : Int) }
def Fn.«core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[measures_core::Transfer]>::into_iter» : RustFn := { name := "core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[measures_core::Transfer]>::into_iter", id := (124319676971447854592490129870882463338 : Int) }
def Fn.«measures_core::is_entered» : RustFn := { name := "measures_core::is_entered", id := (99996953344466597655183869459938806122 : Int) }
def Fn.«core::ptr::write_bytes::<u8>» : RustFn := { name := "core::ptr::write_bytes::<u8>", id := (6157038779858098842332054889553602922 : Int) }
def Fn.«core::slice::iter::Iter::<'_, measures_core::WalletInput<'_>>::new» : RustFn := { name := "core::slice::iter::Iter::<'_, measures_core::WalletInput<'_>>::new", id := (4865364140840155003504889809045094250 : Int) }
def Fn.«alloc::vec::Vec::<i64>::push_mut» : RustFn := { name := "alloc::vec::Vec::<i64>::push_mut", id := (74296324898959148868842393828797666538 : Int) }
def Fn.«core::num::niche_types::UsizeNoHighBit::new_unchecked» : RustFn := { name := "core::num::niche_types::UsizeNoHighBit::new_unchecked", id := (62202774896648454454822457296390184170 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::Addr>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::Addr>::as_ptr", id := (25572929619291810024657978468581378794 : Int) }
def Fn.«measures_core::signed» : RustFn := { name := "measures_core::signed", id := (152207950983254691904393888548254202858 : Int) }
def Fn.«core::ub_checks::check_language_ub::runtime» : RustFn := { name := "core::ub_checks::check_language_ub::runtime", id := (8293199113496313564823340542723244570 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::Transfer>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::Transfer>::as_ptr", id := (4320739834417256609301615259075354 : Int) }
def Fn.«measures_core::flow_of» : RustFn := { name := "measures_core::flow_of", id := (95517358693798509668461464091438901018 : Int) }
def Fn.«core::ptr::non_null::NonNull::<u8>::new» : RustFn := { name := "core::ptr::non_null::NonNull::<u8>::new", id := (13567791049365939511465603814674817434 : Int) }
def Fn.«core::hint::assert_unchecked» : RustFn := { name := "core::hint::assert_unchecked", id := (16377440469314008798110703663154046362 : Int) }
def Fn.«measures_core::net::<{closure@measures_core::balance_now::{closure#0}}>» : RustFn := { name := "measures_core::net::<{closure@measures_core::balance_now::{closure#0}}>", id := (137639471033076419722345549247010461786 : Int) }
def Fn.«measures_core::entry_balance_now» : RustFn := { name := "measures_core::entry_balance_now", id := (51533848712275465313785211171476224602 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const (measures_core::Addr, measures_core::Service)>::cast::<()>» : RustFn := { name := "core::ptr::const_ptr::<impl *const (measures_core::Addr, measures_core::Service)>::cast::<()>", id := (41381798202661393432244821635079796058 : Int) }
def Fn.«core::num::<impl i128>::div_euclid» : RustFn := { name := "core::num::<impl i128>::div_euclid", id := (101710741033183600977920794632833356634 : Int) }
def Fn.«alloc::raw_vec::RawVec::<i64>::new_in» : RustFn := { name := "alloc::raw_vec::RawVec::<i64>::new_in", id := (4735069561926727696581102843956943578 : Int) }
def Fn.«core::num::<impl i32>::is_negative» : RustFn := { name := "core::num::<impl i32>::is_negative", id := (104702614157434132556112359332063469754 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[u8]>::as_mut_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<[u8]>::as_mut_ptr", id := (37679925076467234996693928922114884282 : Int) }
def Fn.«<core::option::Option<u128> as core::cmp::PartialEq>::eq» : RustFn := { name := "<core::option::Option<u128> as core::cmp::PartialEq>::eq", id := (28341425991734352710613786672590254778 : Int) }
def Fn.«alloc::alloc::alloc_zeroed» : RustFn := { name := "alloc::alloc::alloc_zeroed", id := (123847059773672594852050122707372944826 : Int) }
def Fn.«measures_core::balance_at» : RustFn := { name := "measures_core::balance_at", id := (111291866722405496476660062462735384186 : Int) }
def Fn.«measures_core::cash_out_share» : RustFn := { name := "measures_core::cash_out_share", id := (132883368632522198019443523039376393594 : Int) }
def Fn.«core::alloc::layout::Layout::size» : RustFn := { name := "core::alloc::layout::Layout::size", id := (157438735770384541521132994356132496762 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::entry_entered::{closure#0}::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::entry_entered::{closure#0}::{closure#0}}>", id := (117214823550796876099899204071423740154 : Int) }
def Fn.«alloc::raw_vec::RawVecInner::current_memory» : RustFn := { name := "alloc::raw_vec::RawVecInner::current_memory", id := (56626287961827774177464050731916118022 : Int) }
def Fn.«measures_harness::p6_sum_total_in::{closure#0}» : RustFn := { name := "measures_harness::p6_sum_total_in::{closure#0}", id := (29479426858399063113413907732785194246 : Int) }
def Fn.«alloc::raw_vec::RawVec::<i64>::grow_one» : RustFn := { name := "alloc::raw_vec::RawVec::<i64>::grow_one", id := (127161606487840055175724109167356955910 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const ()>::is_null» : RustFn := { name := "core::ptr::const_ptr::<impl *const ()>::is_null", id := (106439309724543491652477240069790166406 : Int) }
def Fn.«core::alloc::layout::Layout::is_size_align_valid» : RustFn := { name := "core::alloc::layout::Layout::is_size_align_valid", id := (1513899124391331020720207430437527622 : Int) }
def Fn.«measures_harness::p7_sum_intra_out» : RustFn := { name := "measures_harness::p7_sum_intra_out", id := (50883907470589961753422381978774277190 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::WalletInput<'_>]>::cast::<measures_core::WalletInput<'_>>» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::WalletInput<'_>]>::cast::<measures_core::WalletInput<'_>>", id := (141980365028926229229236272942833159238 : Int) }
def Fn.«core::alloc::layout::Layout::dangling_ptr» : RustFn := { name := "core::alloc::layout::Layout::dangling_ptr", id := (138794594354331057910137892409944126022 : Int) }
def Fn.«core::ptr::unique::Unique::<u8>::as_non_null_ptr» : RustFn := { name := "core::ptr::unique::Unique::<u8>::as_non_null_ptr", id := (43125326601154586433998159131008321094 : Int) }
def Fn.«measures_core::destroyed_where::<{closure@measures_core::destroyed_up_to::{closure#0}}>» : RustFn := { name := "measures_core::destroyed_where::<{closure@measures_core::destroyed_up_to::{closure#0}}>", id := (40565211057705580325022281550456499782 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut ()>::is_null» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut ()>::is_null", id := (129861568393190027127815186705840649542 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::Event]>::from_ref» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::Event]>::from_ref", id := (8208915883552251216032779123780957222 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::excluded_count::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::excluded_count::{closure#0}}> - shim(None)", id := (134039444182725102852021105820572615462 : Int) }
def Fn.«<core::option::Option<measures_core::Service> as core::cmp::PartialEq>::eq» : RustFn := { name := "<core::option::Option<measures_core::Service> as core::cmp::PartialEq>::eq", id := (61326718931006404314520333969344676646 : Int) }
def Fn.«core::alloc::layout::Layout::pad_to_align» : RustFn := { name := "core::alloc::layout::Layout::pad_to_align", id := (27495917039465501828153631577293627558 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_core::entry_out_before::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_core::entry_out_before::{closure#0}}>", id := (26886602015199144056735248315012215206 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::intra_in::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::intra_in::{closure#0}}> - shim(None)", id := (78562286731278459974090134442163711398 : Int) }
def Fn.«alloc::alloc::handle_alloc_error» : RustFn := { name := "alloc::alloc::handle_alloc_error", id := (35763928229332044939058945503617950630 : Int) }
def Fn.«measures_core::destroyed_where::<{closure@measures_core::destroyed_before::{closure#0}}>» : RustFn := { name := "measures_core::destroyed_where::<{closure@measures_core::destroyed_before::{closure#0}}>", id := (154375295596141711874135121629607448678 : Int) }
def Fn.«measures_core::outside_out» : RustFn := { name := "measures_core::outside_out", id := (51534692669534477398063418720398448230 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_harness::p7_sum_total_out::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_harness::p7_sum_total_out::{closure#0}}> - shim(None)", id := (34665888572210282555454184954409240422 : Int) }
def Fn.«alloc::raw_vec::handle_error» : RustFn := { name := "alloc::raw_vec::handle_error", id := (137313261293118859589707961024576298854 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::intra_in_all::{closure#0}::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::intra_in_all::{closure#0}::{closure#0}}>", id := (163170320801846507150840357809307829990 : Int) }
def Fn.«<core::ptr::non_null::NonNull<u8> as core::convert::From<core::ptr::unique::Unique<u8>>>::from» : RustFn := { name := "<core::ptr::non_null::NonNull<u8> as core::convert::From<core::ptr::unique::Unique<u8>>>::from", id := (106130223563972360203461067908687511014 : Int) }
def Fn.«core::slice::<impl [(measures_core::Addr, measures_core::Service)]>::len» : RustFn := { name := "core::slice::<impl [(measures_core::Addr, measures_core::Service)]>::len", id := (26450109360036455323078686918262548454 : Int) }
def Fn.«core::num::niche_types::UsizeNoHighBit::as_inner» : RustFn := { name := "core::num::niche_types::UsizeNoHighBit::as_inner", id := (76524792621710333307132010564861186070 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut measures_core::WalletInput<'_>>::add» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut measures_core::WalletInput<'_>>::add", id := (134803834790246950387141961563357636758 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_flow::{closure#1}::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_flow::{closure#1}::{closure#0}}> - shim(None)", id := (100316645360875241385345337289675354774 : Int) }
def Fn.«alloc::vec::Vec::<i64>::as_ptr» : RustFn := { name := "alloc::vec::Vec::<i64>::as_ptr", id := (39812739494481306934393751972472771798 : Int) }
def Fn.«<core::option::Option<measures_core::Exclusion> as core::cmp::PartialEq>::ne» : RustFn := { name := "<core::option::Option<measures_core::Exclusion> as core::cmp::PartialEq>::ne", id := (124165926537650361742113659294157083094 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::intra_in_all::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::intra_in_all::{closure#0}}> - shim(None)", id := (98794996787468763230623299936252658646 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_total_out::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_total_out::{closure#0}}> - shim(None)", id := (106229974700925007824530661358143023158 : Int) }
def Fn.«core::slice::<impl [measures_core::WalletInput<'_>]>::iter» : RustFn := { name := "core::slice::<impl [measures_core::WalletInput<'_>]>::iter", id := (34771315695091445337444238872939380918 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::Addr]>::cast::<measures_core::Addr>» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::Addr]>::cast::<measures_core::Addr>", id := (79869249767472903802743071651994318518 : Int) }
def Fn.«measures_core::total_in» : RustFn := { name := "measures_core::total_in", id := (67799406402634783802359323225702727606 : Int) }
def Fn.«core::ptr::metadata::metadata::<[measures_core::Transfer]>» : RustFn := { name := "core::ptr::metadata::metadata::<[measures_core::Transfer]>", id := (64958923131596158790565932119042596214 : Int) }
def Fn.«core::mem::size_of::<usize>» : RustFn := { name := "core::mem::size_of::<usize>", id := (22160329648487024650425616056241082230 : Int) }
def Fn.«core::slice::<impl [measures_core::Event]>::len» : RustFn := { name := "core::slice::<impl [measures_core::Event]>::len", id := (160152293896085570980377288580640377078 : Int) }
def Fn.«measures_core::days_between» : RustFn := { name := "measures_core::days_between", id := (148403683739731866215241937759154226422 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_core::entry_in_after::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_core::entry_in_after::{closure#0}}>", id := (159230573117760846381081483565089144566 : Int) }
def Fn.«measures_core::entry_entered::{closure#0}» : RustFn := { name := "measures_core::entry_entered::{closure#0}", id := (135072998888500863063982182930322198006 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::WalletInput<'_>]>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::WalletInput<'_>]>::as_ptr", id := (161625632429047654105483314846894282254 : Int) }
def Fn.«alloc::vec::Vec::<i64>::len» : RustFn := { name := "alloc::vec::Vec::<i64>::len", id := (16854714100714284733586985440426678542 : Int) }
def Fn.«core::convert::num::<impl core::convert::TryFrom<i128> for i64>::try_from» : RustFn := { name := "core::convert::num::<impl core::convert::TryFrom<i128> for i64>::try_from", id := (165938934790317255210267337532299049230 : Int) }
def Fn.«<roots>» : RustFn := { name := "<roots>", id := (111346825598767891485696918120015726990 : Int) }
def Fn.«<core::slice::iter::Iter<'_, measures_core::Event> as core::iter::traits::iterator::Iterator>::next» : RustFn := { name := "<core::slice::iter::Iter<'_, measures_core::Event> as core::iter::traits::iterator::Iterator>::next", id := (162571403097530554405218137309996097422 : Int) }
def Fn.«measures_core::within_bound» : RustFn := { name := "measures_core::within_bound", id := (51267586590206154897552444110469177678 : Int) }
def Fn.«core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[measures_core::Addr]>::into_iter» : RustFn := { name := "core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[measures_core::Addr]>::into_iter", id := (137391528266959626424394882815600316750 : Int) }
def Fn.«core::ub_checks::check_language_ub» : RustFn := { name := "core::ub_checks::check_language_ub", id := (125971959633468490860113802020913031886 : Int) }
def Fn.«measures_harness::p7_sum_intra_out::{closure#0}» : RustFn := { name := "measures_harness::p7_sum_intra_out::{closure#0}", id := (163693451078721277164270847817654265806 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_harness::p4_total_in_outside::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_harness::p4_total_in_outside::{closure#0}}> - shim(None)", id := (29157045803985362751901289601939455022 : Int) }
def Fn.«measures_harness::p6_sum_total_in» : RustFn := { name := "measures_harness::p6_sum_total_in", id := (1503247299481221690675236454662629678 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::Transfer]>::cast::<measures_core::Transfer>» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::Transfer]>::cast::<measures_core::Transfer>", id := (60428282686454763124692647612101834542 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const ()>::cast::<()>» : RustFn := { name := "core::ptr::const_ptr::<impl *const ()>::cast::<()>", id := (83139301845838812140426862619033923374 : Int) }
def Fn.«core::num::<impl usize>::checked_rem» : RustFn := { name := "core::num::<impl usize>::checked_rem", id := (111168061078370806878320776405740681390 : Int) }
def Fn.«core::ptr::without_provenance::<measures_core::Transfer>» : RustFn := { name := "core::ptr::without_provenance::<measures_core::Transfer>", id := (60337661774966122799101747564469433518 : Int) }
def Fn.«core::num::<impl i128>::checked_mul» : RustFn := { name := "core::num::<impl i128>::checked_mul", id := (163755173204581486606307582953494673070 : Int) }
def Fn.«measures_core::outside_out::{closure#0}» : RustFn := { name := "measures_core::outside_out::{closure#0}", id := (116468818560205540327242798123081907310 : Int) }
def Fn.«alloc::raw_vec::RawVec::<i64>::capacity» : RustFn := { name := "alloc::raw_vec::RawVec::<i64>::capacity", id := (44745325678098933988724379758509161326 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::Transfer>::add» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::Transfer>::add", id := (30681901460409620038372243062960905454 : Int) }
def Fn.«<core::result::Result<(), alloc::collections::TryReserveError> as core::ops::try_trait::FromResidual<core::result::Result<core::convert::Infallible, alloc::collections::TryReserveErrorKind>>>::from_residual» : RustFn := { name := "<core::result::Result<(), alloc::collections::TryReserveError> as core::ops::try_trait::FromResidual<core::result::Result<core::convert::Infallible, alloc::collections::TryReserveErrorKind>>>::from_residual", id := (3649972866682276750260031132098680814 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::WalletInput<'_>>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::WalletInput<'_>>::as_ptr", id := (62925516210879741859752351594359284766 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_total_out::{closure#0}::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_total_out::{closure#0}::{closure#0}}> - shim(None)", id := (18163627935368975149102116133908631070 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[(measures_core::Addr, measures_core::Service)]>::cast::<(measures_core::Addr, measures_core::Service)>» : RustFn := { name := "core::ptr::non_null::NonNull::<[(measures_core::Addr, measures_core::Service)]>::cast::<(measures_core::Addr, measures_core::Service)>", id := (76672830898632376024760280828795731102 : Int) }
def Fn.«measures_core::total_in::{closure#0}» : RustFn := { name := "measures_core::total_in::{closure#0}", id := (45063939650434093148831658757937569182 : Int) }
def Fn.«core::panicking::panic_const::panic_const_rem_overflow» : RustFn := { name := "core::panicking::panic_const::panic_const_rem_overflow", id := (129682491763163224624227209099794581086 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_flow::{closure#1}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_flow::{closure#1}}> - shim(None)", id := (81586232183414344389328134634898778462 : Int) }
def Fn.«core::ptr::metadata::metadata::<[measures_core::WalletInput<'_>]>» : RustFn := { name := "core::ptr::metadata::metadata::<[measures_core::WalletInput<'_>]>", id := (35562570606992815326375387775684821854 : Int) }
def Fn.«measures_core::entry_entered::{closure#0}::{closure#0}» : RustFn := { name := "measures_core::entry_entered::{closure#0}::{closure#0}", id := (127576405105350454494836527455766088926 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::Addr>::add» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::Addr>::add", id := (58078879367950777187314661078413528126 : Int) }
def Fn.«core::slice::<impl [i64]>::len» : RustFn := { name := "core::slice::<impl [i64]>::len", id := (103006123870146594831890364855344597566 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::intra_in_all::{closure#0}::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::intra_in_all::{closure#0}::{closure#0}}> - shim(None)", id := (105507986317261973056398874412496889150 : Int) }
def Fn.«alloc::alloc::Global::grow_impl» : RustFn := { name := "alloc::alloc::Global::grow_impl", id := (134450903551139746219610114852533856062 : Int) }
def Fn.«<core::result::Result<core::ptr::non_null::NonNull<[u8]>, alloc::collections::TryReserveError> as core::ops::try_trait::Try>::branch» : RustFn := { name := "<core::result::Result<core::ptr::non_null::NonNull<[u8]>, alloc::collections::TryReserveError> as core::ops::try_trait::Try>::branch", id := (128086392439726456021532480547896190782 : Int) }
def Fn.«measures_core::entry_entered» : RustFn := { name := "measures_core::entry_entered", id := (42068609249157867006667426977667752574 : Int) }
def Fn.«core::mem::alignment::Alignment::new_unchecked» : RustFn := { name := "core::mem::alignment::Alignment::new_unchecked", id := (84779386130560508945532501790630722302 : Int) }
def Fn.«alloc::vec::Vec::<i64>::as_slice» : RustFn := { name := "alloc::vec::Vec::<i64>::as_slice", id := (127106658233583320123469225743651983102 : Int) }
def Fn.«core::ptr::metadata::metadata::<[measures_core::Addr]>» : RustFn := { name := "core::ptr::metadata::metadata::<[measures_core::Addr]>", id := (147257346081649975004781202351044516862 : Int) }
def Fn.«<measures_core::Kind as core::cmp::PartialEq>::eq» : RustFn := { name := "<measures_core::Kind as core::cmp::PartialEq>::eq", id := (76209884583287549242524292403388365822 : Int) }
def Fn.«<measures_core::Service as core::cmp::PartialEq>::eq» : RustFn := { name := "<measures_core::Service as core::cmp::PartialEq>::eq", id := (112380901098359392362281285615876397569 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const ()>::addr» : RustFn := { name := "core::ptr::const_ptr::<impl *const ()>::addr", id := (161803985446004765602717494014436522753 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut ()>::cast_const» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut ()>::cast_const", id := (99824694764231917654561325830219853569 : Int) }
def Fn.«core::num::<impl i32>::wrapping_sub» : RustFn := { name := "core::num::<impl i32>::wrapping_sub", id := (105153617574338499221308058000684927361 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_core::intra_in_all::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_core::intra_in_all::{closure#0}}>", id := (90929895137770429688729045220369409409 : Int) }
def Fn.«measures_core::intra_out_all::{closure#0}::{closure#0}» : RustFn := { name := "measures_core::intra_out_all::{closure#0}::{closure#0}", id := (10156680341058775952086914819381218177 : Int) }
def Fn.«measures_harness::p3_net_from::{closure#0}» : RustFn := { name := "measures_harness::p3_net_from::{closure#0}", id := (41176467007018175462571162941841370177 : Int) }
def Fn.«<core::result::Result<usize, alloc::collections::TryReserveErrorKind> as core::ops::try_trait::Try>::branch» : RustFn := { name := "<core::result::Result<usize, alloc::collections::TryReserveErrorKind> as core::ops::try_trait::Try>::branch", id := (165696335597575007707009987357056091329 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_in_after::{closure#0}::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_in_after::{closure#0}::{closure#0}}> - shim(None)", id := (4048247711128980577675208924281545921 : Int) }
def Fn.«core::ptr::non_null::NonNull::<(measures_core::Addr, measures_core::Service)>::add» : RustFn := { name := "core::ptr::non_null::NonNull::<(measures_core::Addr, measures_core::Service)>::add", id := (75519218498874853608519262417009958433 : Int) }
def Fn.«measures_core::entry_in_after::{closure#0}::{closure#0}» : RustFn := { name := "measures_core::entry_in_after::{closure#0}::{closure#0}", id := (4953545764819265234547756391486646049 : Int) }
def Fn.«core::ptr::metadata::metadata::<[(measures_core::Addr, measures_core::Service)]>» : RustFn := { name := "core::ptr::metadata::metadata::<[(measures_core::Addr, measures_core::Service)]>", id := (8065808543334035786858105076477125281 : Int) }
def Fn.«core::intrinsics::unlikely» : RustFn := { name := "core::intrinsics::unlikely", id := (102015680453086198088526854363201851617 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_harness::p3_net_from::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_harness::p3_net_from::{closure#0}}> - shim(None)", id := (133007961688092498577168975986884049377 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::entered::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::entered::{closure#0}}>", id := (13803002861887707237554861973918446353 : Int) }
def Fn.«core::alloc::layout::Layout::from_size_alignment_unchecked::precondition_check» : RustFn := { name := "core::alloc::layout::Layout::from_size_alignment_unchecked::precondition_check", id := (77234406999883564707542459045892274961 : Int) }
def Fn.«core::ptr::without_provenance_mut::<measures_core::WalletInput<'_>>» : RustFn := { name := "core::ptr::without_provenance_mut::<measures_core::WalletInput<'_>>", id := (114165756861518670258591579551834597777 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::WalletInput<'_>]>::from_ref» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::WalletInput<'_>]>::from_ref", id := (79711754738149582262792346843381628817 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[u8]>::slice_from_raw_parts» : RustFn := { name := "core::ptr::non_null::NonNull::<[u8]>::slice_from_raw_parts", id := (52290618968297258426887919494194777169 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_core::entry_flow::{closure#1}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_core::entry_flow::{closure#1}}>", id := (124144711575193694220600075136784612433 : Int) }
def Fn.«core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[measures_core::Event]>::into_iter» : RustFn := { name := "core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[measures_core::Event]>::into_iter", id := (161687588462834553207031547910346698193 : Int) }
def Fn.«measures_core::intra_out_all» : RustFn := { name := "measures_core::intra_out_all", id := (107963493478527011692383474805778173905 : Int) }
def Fn.«measures_core::frozen_wallets» : RustFn := { name := "measures_core::frozen_wallets", id := (32139143288902244030511058354401687857 : Int) }
def Fn.«measures_core::destroyed_up_to» : RustFn := { name := "measures_core::destroyed_up_to", id := (142614927543898070567696038481613701041 : Int) }
def Fn.«measures_core::entry_in_after» : RustFn := { name := "measures_core::entry_in_after", id := (37753374067662397641730630690650211441 : Int) }
def Fn.«core::num::<impl usize>::checked_add» : RustFn := { name := "core::num::<impl usize>::checked_add", id := (111169773858784781069763859412315382897 : Int) }
def Fn.«measures_core::is_out» : RustFn := { name := "measures_core::is_out", id := (15105949788919640130616508725303778417 : Int) }
def Fn.«core::ptr::without_provenance_mut::<measures_core::Transfer>» : RustFn := { name := "core::ptr::without_provenance_mut::<measures_core::Transfer>", id := (125974125320309993903175013404123931505 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::Event>::add» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::Event>::add", id := (9207904829272588542523883715153236849 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_core::entry_total_out::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_core::entry_total_out::{closure#0}}>", id := (115011744469500914068853265712690099057 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_total_in::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_total_in::{closure#0}}> - shim(None)", id := (160580605738377917513221295350861862409 : Int) }
def Fn.«core::ptr::without_provenance_mut::<measures_core::Addr>» : RustFn := { name := "core::ptr::without_provenance_mut::<measures_core::Addr>", id := (83552022294026795960772948527828332809 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_harness::p7_sum_total_out::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_harness::p7_sum_total_out::{closure#0}}>", id := (158565271835670828103090176983225319177 : Int) }
def Fn.«core::option::Option::<u128>::is_some» : RustFn := { name := "core::option::Option::<u128>::is_some", id := (53000983883415907701163900125211752329 : Int) }
def Fn.«<alloc::collections::TryReserveErrorKind as core::convert::Into<alloc::collections::TryReserveError>>::into» : RustFn := { name := "<alloc::collections::TryReserveErrorKind as core::convert::Into<alloc::collections::TryReserveError>>::into", id := (123819600136784020340302609127676464201 : Int) }
def Fn.«core::mem::alignment::Alignment::of::<i64>» : RustFn := { name := "core::mem::alignment::Alignment::of::<i64>", id := (33316809311947131378301670612336716105 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const T>::is_null::runtime» : RustFn := { name := "core::ptr::const_ptr::<impl *const T>::is_null::runtime", id := (160077820778930326843760968993846329545 : Int) }
def Fn.«alloc::raw_vec::RawVecInner::set_ptr_and_cap» : RustFn := { name := "alloc::raw_vec::RawVecInner::set_ptr_and_cap", id := (83433643370265996187138584996799381705 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::WalletInput<'_>>::as_ref::<'_>» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::WalletInput<'_>>::as_ref::<'_>", id := (56532799776204178023673094065192980681 : Int) }
def Fn.«measures_core::entry_out_before_freeze::{closure#0}::{closure#0}» : RustFn := { name := "measures_core::entry_out_before_freeze::{closure#0}::{closure#0}", id := (24437052903294574386076225551448230345 : Int) }
def Fn.«measures_core::entered» : RustFn := { name := "measures_core::entered", id := (11995100868942866226241463639631557577 : Int) }
def Fn.«<measures_core::EventName as core::cmp::PartialEq>::eq» : RustFn := { name := "<measures_core::EventName as core::cmp::PartialEq>::eq", id := (167142074584558168106178292367753361961 : Int) }
def Fn.«measures_core::entry_out_before» : RustFn := { name := "measures_core::entry_out_before", id := (104519507095727142752917747399197823145 : Int) }
def Fn.«core::ptr::non_null::NonNull::<u8>::new_unchecked» : RustFn := { name := "core::ptr::non_null::NonNull::<u8>::new_unchecked", id := (27768913385881307205884989187349655977 : Int) }
def Fn.«<measures_core::Addr as core::cmp::PartialEq>::eq» : RustFn := { name := "<measures_core::Addr as core::cmp::PartialEq>::eq", id := (9388751177304419529093714327486476649 : Int) }
def Fn.«measures_core::balance_now» : RustFn := { name := "measures_core::balance_now", id := (65206358129335599045824807645775522153 : Int) }
def Fn.«core::num::<impl usize>::unchecked_sub» : RustFn := { name := "core::num::<impl usize>::unchecked_sub", id := (111290173319499184905145080625017445097 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::entry_total_in::{closure#0}::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::entry_total_in::{closure#0}::{closure#0}}>", id := (115198035155440292384194719360240559849 : Int) }
def Fn.«<core::option::Option<measures_core::Exclusion> as core::cmp::PartialEq>::eq» : RustFn := { name := "<core::option::Option<measures_core::Exclusion> as core::cmp::PartialEq>::eq", id := (124165928289335517330926748276418749929 : Int) }
def Fn.«<alloc::collections::TryReserveError as core::convert::From<alloc::collections::TryReserveErrorKind>>::from» : RustFn := { name := "<alloc::collections::TryReserveError as core::convert::From<alloc::collections::TryReserveErrorKind>>::from", id := (67807337006868039080907425562898558441 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::intra_out_all::{closure#0}::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::intra_out_all::{closure#0}::{closure#0}}>", id := (35221229849732258869912841981458546665 : Int) }
def Fn.«<core::result::Result<core::alloc::layout::Layout, alloc::collections::TryReserveError> as core::ops::try_trait::Try>::branch» : RustFn := { name := "<core::result::Result<core::alloc::layout::Layout, alloc::collections::TryReserveError> as core::ops::try_trait::Try>::branch", id := (143523359693992739354056955806012159001 : Int) }
def Fn.«measures_core::entry_total_in::{closure#0}» : RustFn := { name := "measures_core::entry_total_in::{closure#0}", id := (123363077061991497057247947833465081113 : Int) }
def Fn.«core::num::<impl u128>::overflowing_mul» : RustFn := { name := "core::num::<impl u128>::overflowing_mul", id := (63041717955937800355273004794978692377 : Int) }
def Fn.«core::ptr::copy_nonoverlapping::precondition_check» : RustFn := { name := "core::ptr::copy_nonoverlapping::precondition_check", id := (100431143942263993614418525739290292377 : Int) }
def Fn.«core::ptr::without_provenance::<measures_core::Event>» : RustFn := { name := "core::ptr::without_provenance::<measures_core::Event>", id := (153339075673859478805431939892769993881 : Int) }
def Fn.«measures_core::entry_median_days» : RustFn := { name := "measures_core::entry_median_days", id := (27865914177569428570432903859496141465 : Int) }
def Fn.«core::ptr::drop_in_place::<alloc::raw_vec::RawVec<i64>> - shim(Some(alloc::raw_vec::RawVec<i64>))» : RustFn := { name := "core::ptr::drop_in_place::<alloc::raw_vec::RawVec<i64>> - shim(Some(alloc::raw_vec::RawVec<i64>))", id := (60394262871429584621821525933684428185 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_out_before::{closure#0}::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_out_before::{closure#0}::{closure#0}}> - shim(None)", id := (20318515185707882532702095912295260249 : Int) }
def Fn.«core::num::<impl i128>::saturating_neg» : RustFn := { name := "core::num::<impl i128>::saturating_neg", id := (147617391277565275998532112130573466457 : Int) }
def Fn.«<core::slice::iter::Iter<'_, measures_core::WalletInput<'_>> as core::iter::traits::iterator::Iterator>::next» : RustFn := { name := "<core::slice::iter::Iter<'_, measures_core::WalletInput<'_>> as core::iter::traits::iterator::Iterator>::next", id := (66639518849683733685324247174053874905 : Int) }
def Fn.«core::panicking::panic_fmt» : RustFn := { name := "core::panicking::panic_fmt", id := (147926033520287209778724033037805791961 : Int) }
def Fn.«alloc::raw_vec::layout_array» : RustFn := { name := "alloc::raw_vec::layout_array", id := (3677246194331357616087364698423192281 : Int) }
def Fn.«core::ptr::non_null::NonNull::<i64>::add» : RustFn := { name := "core::ptr::non_null::NonNull::<i64>::add", id := (79770416137653986518514098775538561849 : Int) }
def Fn.«measures_core::intra_out» : RustFn := { name := "measures_core::intra_out", id := (9320192947370823477160767554337900345 : Int) }
def Fn.«measures_core::out_from::{closure#0}» : RustFn := { name := "measures_core::out_from::{closure#0}", id := (22082992108853640622251709654315579577 : Int) }
def Fn.«core::ptr::metadata::metadata::<[i64]>» : RustFn := { name := "core::ptr::metadata::metadata::<[i64]>", id := (115012642137035126374974194162831358137 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::intra_out::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::intra_out::{closure#0}}>", id := (97504694879796284715564439450976916665 : Int) }
def Fn.«measures_core::entry_out_before_freeze» : RustFn := { name := "measures_core::entry_out_before_freeze", id := (113626942618994288126197643695348577977 : Int) }
def Fn.«core::num::<impl i128>::saturating_mul» : RustFn := { name := "core::num::<impl i128>::saturating_mul", id := (147617130869450372083079005450312552953 : Int) }
def Fn.«core::num::<impl u128>::saturating_sub» : RustFn := { name := "core::num::<impl u128>::saturating_sub", id := (51306553160394310575622415022128450553 : Int) }
def Fn.«measures_core::entry_out_before::{closure#0}::{closure#0}» : RustFn := { name := "measures_core::entry_out_before::{closure#0}::{closure#0}", id := (28520342496051634364078800181177560057 : Int) }
def Fn.«core::ptr::metadata::metadata::<[measures_core::Event]>» : RustFn := { name := "core::ptr::metadata::metadata::<[measures_core::Event]>", id := (19064689789034538771553265330700733701 : Int) }
def Fn.«core::slice::<impl [(measures_core::Addr, measures_core::Service)]>::iter» : RustFn := { name := "core::slice::<impl [(measures_core::Addr, measures_core::Service)]>::iter", id := (62560709921778081848596981573600650373 : Int) }
def Fn.«core::num::<impl i128>::overflowing_mul» : RustFn := { name := "core::num::<impl i128>::overflowing_mul", id := (165892153766735122258757374918732772485 : Int) }
def Fn.«measures_core::total_out::{closure#0}» : RustFn := { name := "measures_core::total_out::{closure#0}", id := (112585279077816451242320256560346438277 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::total_out::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::total_out::{closure#0}}> - shim(None)", id := (124110465501720540724630394927126105477 : Int) }
def Fn.«core::slice::iter::Iter::<'_, measures_core::Event>::new» : RustFn := { name := "core::slice::iter::Iter::<'_, measures_core::Event>::new", id := (126078629522084611406446340567458916229 : Int) }
def Fn.«core::num::<impl u128>::saturating_mul» : RustFn := { name := "core::num::<impl u128>::saturating_mul", id := (51307493120838499729152864278079055749 : Int) }
def Fn.«measures_core::count_rows::<{closure@measures_core::flow_of::{closure#0}}>» : RustFn := { name := "measures_core::count_rows::<{closure@measures_core::flow_of::{closure#0}}>", id := (146555151509473920336891879779604733829 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const (measures_core::Addr, measures_core::Service)>::addr» : RustFn := { name := "core::ptr::const_ptr::<impl *const (measures_core::Addr, measures_core::Service)>::addr", id := (25375983753568066296121181820896871749 : Int) }
def Fn.«measures_core::sum_int::<{closure@measures_core::entry_balance_now::{closure#0}}>» : RustFn := { name := "measures_core::sum_int::<{closure@measures_core::entry_balance_now::{closure#0}}>", id := (60346403480602777902845936285364129093 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut i64>::cast_const» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut i64>::cast_const", id := (12852031777690953841952713218068170693 : Int) }
def Fn.«<alloc::vec::Vec<i64> as core::ops::drop::Drop>::drop» : RustFn := { name := "<alloc::vec::Vec<i64> as core::ops::drop::Drop>::drop", id := (24759734282207926259542802663516802085 : Int) }
def Fn.«measures_core::destroyed_before» : RustFn := { name := "measures_core::destroyed_before", id := (54500417335357140383064618910774515493 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut i64>::add» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut i64>::add", id := (79404211527670258664185277661297775781 : Int) }
def Fn.«core::option::Option::<measures_core::Addr>::is_none» : RustFn := { name := "core::option::Option::<measures_core::Addr>::is_none", id := (148203144565070232051634579342243120805 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::entry_out_before_freeze::{closure#0}::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::entry_out_before_freeze::{closure#0}::{closure#0}}>", id := (146705389172672086303314489250440887973 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::cash_out_amount::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::cash_out_amount::{closure#0}}> - shim(None)", id := (145859432264588124592646533295988928933 : Int) }
def Fn.«core::ub_checks::maybe_is_aligned» : RustFn := { name := "core::ub_checks::maybe_is_aligned", id := (113294623784972233178818470325999142309 : Int) }
def Fn.«core::cmp::impls::<impl core::cmp::PartialOrd for usize>::lt» : RustFn := { name := "core::cmp::impls::<impl core::cmp::PartialOrd for usize>::lt", id := (50392246297201586718602092513671043173 : Int) }
def Fn.«measures_core::cash_out_amount::{closure#0}» : RustFn := { name := "measures_core::cash_out_amount::{closure#0}", id := (124894520164131115422381101189632139877 : Int) }
def Fn.«core::ub_checks::maybe_is_nonoverlapping» : RustFn := { name := "core::ub_checks::maybe_is_nonoverlapping", id := (70477162623339778124710181476204269925 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_harness::p6_sum_intra_in::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_harness::p6_sum_intra_in::{closure#0}}>", id := (164325089144634284016191677379422197605 : Int) }
def Fn.«alloc::alloc::Global::grow_impl_runtime» : RustFn := { name := "alloc::alloc::Global::grow_impl_runtime", id := (39481146915029186985395603080595956453 : Int) }
def Fn.«core::num::<impl usize>::unchecked_mul» : RustFn := { name := "core::num::<impl usize>::unchecked_mul", id := (111288152830519345743153967317520323605 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut measures_core::Event>::add» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut measures_core::Event>::add", id := (1803450009574189221848432693157835669 : Int) }
def Fn.«core::mem::alignment::Alignment::new» : RustFn := { name := "core::mem::alignment::Alignment::new", id := (94811258384883494164833916411326412629 : Int) }
def Fn.«core::num::<impl usize>::checked_div» : RustFn := { name := "core::num::<impl usize>::checked_div", id := (111170088625156295016086181981873396437 : Int) }
def Fn.«alloc::raw_vec::min_non_zero_cap» : RustFn := { name := "alloc::raw_vec::min_non_zero_cap", id := (39152540050389068933814620655306748885 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut measures_core::Event>::cast_const» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut measures_core::Event>::cast_const", id := (163173063950892208140960718473459673141 : Int) }
def Fn.«core::num::<impl usize>::count_ones» : RustFn := { name := "core::num::<impl usize>::count_ones", id := (25578878029867070740993707261973383477 : Int) }
def Fn.«core::slice::<impl [measures_core::Event]>::iter» : RustFn := { name := "core::slice::<impl [measures_core::Event]>::iter", id := (48114676950930803435363222497902519605 : Int) }
def Fn.«<model of rust_begin_unwind at for<'a, 'b> unsafe fn(&'a core::panic::panic_info::PanicInfo<'b>) -> !>» : RustFn := { name := "<model of rust_begin_unwind at for<'a, 'b> unsafe fn(&'a core::panic::panic_info::PanicInfo<'b>) -> !>", id := (68946756260106242119671535806954370741 : Int) }
def Fn.«measures_core::share» : RustFn := { name := "measures_core::share", id := (15724048085132942958210344967606729717 : Int) }
def Fn.«measures_core::in_after_listing::{closure#0}» : RustFn := { name := "measures_core::in_after_listing::{closure#0}", id := (42777983856948386766411272182238026253 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_flow::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_flow::{closure#0}}> - shim(None)", id := (41005444886877222612597819346954006285 : Int) }
def Fn.«measures_harness::p3_destroyed_between» : RustFn := { name := "measures_harness::p3_destroyed_between", id := (144612273413920872187966347044225745037 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::intra_out_all::{closure#0}::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::intra_out_all::{closure#0}::{closure#0}}> - shim(None)", id := (119015821562081716069519088875255538253 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::Transfer>::as_ref::<'_>» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::Transfer>::as_ref::<'_>", id := (41199386076364570706172314723960600141 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const i64>::addr» : RustFn := { name := "core::ptr::const_ptr::<impl *const i64>::addr", id := (165895016546246348742234297002670840013 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::out_from::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::out_from::{closure#0}}>", id := (75905159986247157678960183530995827917 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut (measures_core::Addr, measures_core::Service)>::add» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut (measures_core::Addr, measures_core::Service)>::add", id := (14404679776195155241246670864979777229 : Int) }
def Fn.«core::alloc::layout::Layout::repeat_packed» : RustFn := { name := "core::alloc::layout::Layout::repeat_packed", id := (168089732307834612385201032437036316717 : Int) }
def Fn.«alloc::alloc::handle_alloc_error::rt_error» : RustFn := { name := "alloc::alloc::handle_alloc_error::rt_error", id := (54101321794188567969341356143162473517 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::in_after_listing::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::in_after_listing::{closure#0}}>", id := (114880942855496114903740285434193003117 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut (measures_core::Addr, measures_core::Service)>::cast_const» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut (measures_core::Addr, measures_core::Service)>::cast_const", id := (1073296643220029752533275444473683565 : Int) }
def Fn.«core::ptr::non_null::NonNull::<u8>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<u8>::as_ptr", id := (115599996459920504952629289085919555437 : Int) }
def Fn.«core::ptr::copy_nonoverlapping::<u8>» : RustFn := { name := "core::ptr::copy_nonoverlapping::<u8>", id := (140604318858409806334511923735243566061 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_out_before_freeze::{closure#0}::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_out_before_freeze::{closure#0}::{closure#0}}> - shim(None)", id := (50234912873002830183969404159668664349 : Int) }
def Fn.«core::num::<impl i128>::saturating_sub» : RustFn := { name := "core::num::<impl i128>::saturating_sub", id := (147619907086161873869737296976232523293 : Int) }
def Fn.«core::slice::<impl [i64]>::iter» : RustFn := { name := "core::slice::<impl [i64]>::iter", id := (168447289767692699038862843403721324317 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::Event]>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::Event]>::as_ptr", id := (86977702134650396875065895603399170461 : Int) }
def Fn.«core::alloc::layout::Layout::from_size_align_unchecked::precondition_check» : RustFn := { name := "core::alloc::layout::Layout::from_size_align_unchecked::precondition_check", id := (88366601719143675750728890129810752925 : Int) }
def Fn.«core::num::<impl i32>::wrapping_neg» : RustFn := { name := "core::num::<impl i32>::wrapping_neg", id := (105156316895166520757285193892581105757 : Int) }
def Fn.«core::ptr::drop_in_place::<alloc::collections::TryReserveErrorKind> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<alloc::collections::TryReserveErrorKind> - shim(None)", id := (139167561489778771649592793087087197533 : Int) }
def Fn.«measures_core::entry_flow::{closure#0}» : RustFn := { name := "measures_core::entry_flow::{closure#0}", id := (120058228031266064940465681159809162205 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::Addr>::as_ref::<'_>» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::Addr>::as_ref::<'_>", id := (47926618546057724419533354687250869693 : Int) }
def Fn.«core::ptr::drop_in_place::<alloc::alloc::Global> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<alloc::alloc::Global> - shim(None)", id := (9459721848761618239594010602645681085 : Int) }
def Fn.«core::panicking::panic» : RustFn := { name := "core::panicking::panic", id := (41997889556724019396752353223512001469 : Int) }
def Fn.«core::mem::align_of::<u8>» : RustFn := { name := "core::mem::align_of::<u8>", id := (164851211582262038502057209081802231421 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const measures_core::Event>::addr» : RustFn := { name := "core::ptr::const_ptr::<impl *const measures_core::Event>::addr", id := (130806762878675743165135597668166811261 : Int) }
def Fn.«core::str::<impl str>::as_ptr» : RustFn := { name := "core::str::<impl str>::as_ptr", id := (51146926204421869741299086106099015037 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::out_from::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::out_from::{closure#0}}> - shim(None)", id := (132163836478177993226975778795300542973 : Int) }
def Fn.«<__rust_alloc_zeroed>» : RustFn := { name := "<__rust_alloc_zeroed>", id := (138023929135327950303016430493971848701 : Int) }
def Fn.«measures_core::sorted_copy» : RustFn := { name := "measures_core::sorted_copy", id := (86802209645957363934105081573470477821 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::in_after_listing::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::in_after_listing::{closure#0}}> - shim(None)", id := (24736616983340471614579128689418310653 : Int) }
def Fn.«core::ub_checks::maybe_is_aligned::runtime» : RustFn := { name := "core::ub_checks::maybe_is_aligned::runtime", id := (94135282118917330986203083657546969603 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_harness::p3_destroyed_between::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_harness::p3_destroyed_between::{closure#0}}> - shim(None)", id := (137227608877429727269373990879807418755 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_core::entry_entered::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_core::entry_entered::{closure#0}}>", id := (91403016190919979611410853946356233091 : Int) }
def Fn.«core::ptr::unique::Unique::<u8>::from_non_null» : RustFn := { name := "core::ptr::unique::Unique::<u8>::from_non_null", id := (34058574332347434271058992449810054211 : Int) }
def Fn.«alloc::alloc::Global::alloc_impl_runtime» : RustFn := { name := "alloc::alloc::Global::alloc_impl_runtime", id := (120453461381146450023599387009246256323 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut u8>::write_bytes» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut u8>::write_bytes", id := (41517800456597582213531511079241409219 : Int) }
def Fn.«core::ub_checks::maybe_is_nonoverlapping::runtime» : RustFn := { name := "core::ub_checks::maybe_is_nonoverlapping::runtime", id := (142972254525695730712245658987545275075 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::Addr]>::from_ref» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::Addr]>::from_ref", id := (67233238836689488864398510775139963555 : Int) }
def Fn.«alloc::raw_vec::RawVecInner::deallocate» : RustFn := { name := "alloc::raw_vec::RawVecInner::deallocate", id := (31434483290614948538156115365987881379 : Int) }
def Fn.«<usize as core::cmp::Ord>::max» : RustFn := { name := "<usize as core::cmp::Ord>::max", id := (138752851600634758621163758892398058915 : Int) }
def Fn.«alloc::raw_vec::RawVecInner::capacity» : RustFn := { name := "alloc::raw_vec::RawVecInner::capacity", id := (2787533845767797387003857591655826915 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::flow_of::{closure#1}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::flow_of::{closure#1}}> - shim(None)", id := (144769441312258939972716358153123310611 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut u8>::add» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut u8>::add", id := (90255798707353237632766695359465834003 : Int) }
def Fn.«measures_core::entry_in_after::{closure#0}» : RustFn := { name := "measures_core::entry_in_after::{closure#0}", id := (162986994688153842762757937939047227539 : Int) }
def Fn.«<model of __rust_realloc at unsafe fn(core::ptr::non_null::NonNull<u8>, usize, core::mem::alignment::Alignment, usize) -> *mut u8>» : RustFn := { name := "<model of __rust_realloc at unsafe fn(core::ptr::non_null::NonNull<u8>, usize, core::mem::alignment::Alignment, usize) -> *mut u8>", id := (118080666243311002634421334646216227475 : Int) }
def Fn.«<model of __rust_alloc at unsafe fn(usize, core::mem::alignment::Alignment) -> *mut u8>» : RustFn := { name := "<model of __rust_alloc at unsafe fn(usize, core::mem::alignment::Alignment) -> *mut u8>", id := (165076692049790485773240997561554888083 : Int) }
def Fn.«alloc::raw_vec::RawVecInner::grow_one» : RustFn := { name := "alloc::raw_vec::RawVecInner::grow_one", id := (92703185450699461310891731052400336787 : Int) }
def Fn.«core::ub_checks::maybe_is_aligned_and_not_null» : RustFn := { name := "core::ub_checks::maybe_is_aligned_and_not_null", id := (157219388959433426349431424944048155731 : Int) }
def Fn.«measures_core::lost_term» : RustFn := { name := "measures_core::lost_term", id := (124729356424833247284261568778914441555 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[(measures_core::Addr, measures_core::Service)]>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<[(measures_core::Addr, measures_core::Service)]>::as_ptr", id := (75649948213100342550097499955019179859 : Int) }
def Fn.«alloc::alloc::Global::deallocate_impl» : RustFn := { name := "alloc::alloc::Global::deallocate_impl", id := (47496632232729503092805340585387331411 : Int) }
def Fn.«measures_core::destroyed_up_to::{closure#0}» : RustFn := { name := "measures_core::destroyed_up_to::{closure#0}", id := (38167363418140704367168719375601409491 : Int) }
def Fn.«core::alloc::layout::Layout::max_size_for_alignment» : RustFn := { name := "core::alloc::layout::Layout::max_size_for_alignment", id := (133490706711151540031715474771072890835 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_harness::p6_sum_total_in::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_harness::p6_sum_total_in::{closure#0}}>", id := (95362042631629341816094435028713920179 : Int) }
def Fn.«measures_harness::p3_net_from» : RustFn := { name := "measures_harness::p3_net_from", id := (38759509146005748560268526086038552243 : Int) }
def Fn.«core::ptr::drop_in_place::<core::alloc::AllocError> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<core::alloc::AllocError> - shim(None)", id := (481397612137674021570350021903053747 : Int) }
def Fn.«core::ptr::drop_in_place::<[i64]> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<[i64]> - shim(None)", id := (52424601138576153774215501147679265395 : Int) }
def Fn.«measures_core::intra_out_all::{closure#0}» : RustFn := { name := "measures_core::intra_out_all::{closure#0}", id := (49286829372676041888548842784707585779 : Int) }
def Fn.«core::num::<impl usize>::is_power_of_two» : RustFn := { name := "core::num::<impl usize>::is_power_of_two", id := (135016520430035734729944164442811350515 : Int) }
def Fn.«core::num::<impl usize>::saturating_sub» : RustFn := { name := "core::num::<impl usize>::saturating_sub", id := (115063234644173697430965374516243662347 : Int) }
def Fn.«core::num::<impl usize>::overflowing_sub» : RustFn := { name := "core::num::<impl usize>::overflowing_sub", id := (4514301050334563864545853509350701195 : Int) }
def Fn.«<core::alloc::AllocError as core::convert::From<core::alloc::AllocError>>::from» : RustFn := { name := "<core::alloc::AllocError as core::convert::From<core::alloc::AllocError>>::from", id := (49636964163109796980349569783135544459 : Int) }
def Fn.«measures_core::entry_out_before_freeze::{closure#0}» : RustFn := { name := "measures_core::entry_out_before_freeze::{closure#0}", id := (32865448536975549085914095774889153867 : Int) }
def Fn.«core::panicking::panic_const::panic_const_div_overflow» : RustFn := { name := "core::panicking::panic_const::panic_const_div_overflow", id := (11700304378537838507404550349930224971 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::total_out::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::total_out::{closure#0}}>", id := (36038839700503891886919653813577376587 : Int) }
def Fn.«core::mem::alignment::Alignment::new_unchecked::precondition_check» : RustFn := { name := "core::mem::alignment::Alignment::new_unchecked::precondition_check", id := (21066019558969471209604507512463175883 : Int) }
def Fn.«measures_core::intra_out::{closure#0}» : RustFn := { name := "measures_core::intra_out::{closure#0}", id := (107689516951185281551166644353415518923 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_flow::{closure#0}::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_flow::{closure#0}::{closure#0}}> - shim(None)", id := (146399224430170538694381498314661304011 : Int) }
def Fn.«core::ptr::drop_in_place::<i64> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<i64> - shim(None)", id := (119614842876185249638290315440301712843 : Int) }
def Fn.«core::ptr::drop_in_place::<alloc::vec::Vec<i64>> - shim(Some(alloc::vec::Vec<i64>))» : RustFn := { name := "core::ptr::drop_in_place::<alloc::vec::Vec<i64>> - shim(Some(alloc::vec::Vec<i64>))", id := (104268806474703823912237046933302300715 : Int) }
def Fn.«core::convert::num::<impl core::convert::From<u64> for i128>::from» : RustFn := { name := "core::convert::num::<impl core::convert::From<u64> for i128>::from", id := (77829701632047286089400729082774238251 : Int) }
def Fn.«measures_core::entry_total_in::{closure#0}::{closure#0}» : RustFn := { name := "measures_core::entry_total_in::{closure#0}::{closure#0}", id := (155607251553137635297612253177678973995 : Int) }
def Fn.«core::mem::size_of::<u8>» : RustFn := { name := "core::mem::size_of::<u8>", id := (148201799907801447120287135722096862507 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_out_before_freeze::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_out_before_freeze::{closure#0}}> - shim(None)", id := (13517739625114150053253035956660802987 : Int) }
def Fn.«core::slice::<impl [measures_core::Transfer]>::len» : RustFn := { name := "core::slice::<impl [measures_core::Transfer]>::len", id := (51572696748894122340324985285700780971 : Int) }
def Fn.«measures_core::contains» : RustFn := { name := "measures_core::contains", id := (106979054236600903662421993734911753323 : Int) }
def Fn.«<model of __rust_alloc_zeroed at unsafe fn(usize, core::mem::alignment::Alignment) -> *mut u8>» : RustFn := { name := "<model of __rust_alloc_zeroed at unsafe fn(usize, core::mem::alignment::Alignment) -> *mut u8>", id := (154236277240562363081922197168511224427 : Int) }
def Fn.«core::ptr::without_provenance::<(measures_core::Addr, measures_core::Service)>» : RustFn := { name := "core::ptr::without_provenance::<(measures_core::Addr, measures_core::Service)>", id := (31920172614233531109223334067294158443 : Int) }
def Fn.«core::slice::<impl [i64]>::get::<usize>» : RustFn := { name := "core::slice::<impl [i64]>::get::<usize>", id := (51477853750974591513676011770278248043 : Int) }
def Fn.«core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[i64]>::into_iter» : RustFn := { name := "core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[i64]>::into_iter", id := (169192709839889592318097424990688115563 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::balance_now::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::balance_now::{closure#0}}> - shim(None)", id := (102551213846329455256428601842395784427 : Int) }
def Fn.«alloc::vec::Vec::<i64>::push» : RustFn := { name := "alloc::vec::Vec::<i64>::push", id := (140789541591648091605485956771745964011 : Int) }
def Fn.«core::ptr::non_null::NonNull::<T>::new_unchecked::precondition_check» : RustFn := { name := "core::ptr::non_null::NonNull::<T>::new_unchecked::precondition_check", id := (113646823193690484839799586794807498779 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const u8>::addr» : RustFn := { name := "core::ptr::const_ptr::<impl *const u8>::addr", id := (159476780519930775813975674039133193755 : Int) }
def Fn.«core::slice::iter::Iter::<'_, (measures_core::Addr, measures_core::Service)>::new» : RustFn := { name := "core::slice::iter::Iter::<'_, (measures_core::Addr, measures_core::Service)>::new", id := (40958393893070734618840488265442204955 : Int) }
def Fn.«measures_core::count_rows::<{closure@measures_core::excluded_count::{closure#0}}>» : RustFn := { name := "measures_core::count_rows::<{closure@measures_core::excluded_count::{closure#0}}>", id := (128451714125567271394605342875936184091 : Int) }
def Fn.«<core::slice::iter::Iter<'_, measures_core::Transfer> as core::iter::traits::iterator::Iterator>::next» : RustFn := { name := "<core::slice::iter::Iter<'_, measures_core::Transfer> as core::iter::traits::iterator::Iterator>::next", id := (27423266717220713137097584844019128091 : Int) }
def Fn.«core::convert::num::<impl core::convert::TryFrom<u128> for i128>::try_from» : RustFn := { name := "core::convert::num::<impl core::convert::TryFrom<u128> for i128>::try_from", id := (80840454569529349484120294563218781979 : Int) }
def Fn.«measures_core::entry_out_before::{closure#0}» : RustFn := { name := "measures_core::entry_out_before::{closure#0}", id := (114038421773712552994213000941168689819 : Int) }
def Fn.«core::ptr::slice_from_raw_parts_mut::<i64>» : RustFn := { name := "core::ptr::slice_from_raw_parts_mut::<i64>", id := (103688248229336969111811171353066909595 : Int) }
def Fn.«measures_core::balance_now::{closure#0}» : RustFn := { name := "measures_core::balance_now::{closure#0}", id := (47243871268978758676525936597904117851 : Int) }
def Fn.«core::ptr::mut_ptr::<impl *mut u8>::cast_const» : RustFn := { name := "core::ptr::mut_ptr::<impl *mut u8>::cast_const", id := (71316173817283571063256713641929938011 : Int) }
def Fn.«measures_core::out_from» : RustFn := { name := "measures_core::out_from", id := (61455922524233776701846409690651099995 : Int) }
def Fn.«measures_core::entry_total_in» : RustFn := { name := "measures_core::entry_total_in", id := (33298514512883157178963120857846398011 : Int) }
def Fn.«measures_core::is_added» : RustFn := { name := "measures_core::is_added", id := (141888548776589087245287003146987620667 : Int) }
def Fn.«measures_core::sum_nat::<{closure@measures_harness::p7_sum_intra_out::{closure#0}}>» : RustFn := { name := "measures_core::sum_nat::<{closure@measures_harness::p7_sum_intra_out::{closure#0}}>", id := (23780586156368415933827286815533869755 : Int) }
def Fn.«measures_core::entered::{closure#0}» : RustFn := { name := "measures_core::entered::{closure#0}", id := (79188934918549988738064585011728807867 : Int) }
def Fn.«alloc::vec::Vec::<i64>::as_mut_ptr» : RustFn := { name := "alloc::vec::Vec::<i64>::as_mut_ptr", id := (122185259636969163478726514469137180795 : Int) }
def Fn.«core::str::<impl str>::len» : RustFn := { name := "core::str::<impl str>::len", id := (158487094977812692205751313987658244731 : Int) }
def Fn.«measures_core::count_rows::<{closure@measures_core::entry_flow::{closure#1}::{closure#0}}>» : RustFn := { name := "measures_core::count_rows::<{closure@measures_core::entry_flow::{closure#1}::{closure#0}}>", id := (165620604382061162410266498708184618619 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const measures_core::WalletInput<'_>>::cast::<()>» : RustFn := { name := "core::ptr::const_ptr::<impl *const measures_core::WalletInput<'_>>::cast::<()>", id := (125180471952781696116831114659554049659 : Int) }
def Fn.«<measures_core::Asset as core::cmp::PartialEq>::ne» : RustFn := { name := "<measures_core::Asset as core::cmp::PartialEq>::ne", id := (58468321633540004016562776839189866363 : Int) }
def Fn.«core::slice::<impl [measures_core::Addr]>::len» : RustFn := { name := "core::slice::<impl [measures_core::Addr]>::len", id := (164342912779348683585930480404007679867 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[u8]>::new_unchecked» : RustFn := { name := "core::ptr::non_null::NonNull::<[u8]>::new_unchecked", id := (127377559468416050212117056059407157499 : Int) }
def Fn.«measures_core::any_frozen» : RustFn := { name := "measures_core::any_frozen", id := (16665250948912378485073870135555922171 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::intra_out_all::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::intra_out_all::{closure#0}}> - shim(None)", id := (92945026185618060489591283962303103995 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[u8]>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<[u8]>::as_ptr", id := (83014004595660438786940302757980962811 : Int) }
def Fn.«<usize as core::slice::index::SliceIndex<[i64]>>::get» : RustFn := { name := "<usize as core::slice::index::SliceIndex<[i64]>>::get", id := (153800578472752877739731681114000476935 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[i64]>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<[i64]>::as_ptr", id := (33641599400220378050084743514181331079 : Int) }
def Fn.«core::ptr::non_null::NonNull::<measures_core::Event>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<measures_core::Event>::as_ptr", id := (105768644271753449615099609502596808071 : Int) }
def Fn.«core::alloc::layout::Layout::from_size_alignment» : RustFn := { name := "core::alloc::layout::Layout::from_size_alignment", id := (156487523703013109260695419887219505031 : Int) }
def Fn.«measures_core::cash_out_amount» : RustFn := { name := "measures_core::cash_out_amount", id := (74524781063658121445817721904577974151 : Int) }
def Fn.«alloc::raw_vec::RawVecInner::new_in» : RustFn := { name := "alloc::raw_vec::RawVecInner::new_in", id := (142753410242668948467124988984295651399 : Int) }
def Fn.«core::ptr::without_provenance::<i64>» : RustFn := { name := "core::ptr::without_provenance::<i64>", id := (43698762440787963631570287904119805639 : Int) }
def Fn.«core::ptr::unique::Unique::<u8>::cast::<i64>» : RustFn := { name := "core::ptr::unique::Unique::<u8>::cast::<i64>", id := (6028644004536945499876189721573664295 : Int) }
def Fn.«measures_core::total_out» : RustFn := { name := "measures_core::total_out", id := (138056680960788194462092314669719266599 : Int) }
def Fn.«alloc::vec::Vec::<i64>::new» : RustFn := { name := "alloc::vec::Vec::<i64>::new", id := (16854529803319391152062595039419615655 : Int) }
def Fn.«alloc::raw_vec::RawVecInner::non_null::<i64>» : RustFn := { name := "alloc::raw_vec::RawVecInner::non_null::<i64>", id := (96234344054874586040152234748703823207 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const measures_core::Addr>::cast::<()>» : RustFn := { name := "core::ptr::const_ptr::<impl *const measures_core::Addr>::cast::<()>", id := (118102669590072013398781157348506424679 : Int) }
def Fn.«core::convert::num::<impl core::convert::From<i64> for i128>::from» : RustFn := { name := "core::convert::num::<impl core::convert::From<i64> for i128>::from", id := (134716058738344309347494763134281807895 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_out_before::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_out_before::{closure#0}}> - shim(None)", id := (31723551274520305307135610888624866071 : Int) }
def Fn.«measures_core::net::<{closure@measures_core::balance_at::{closure#0}}>» : RustFn := { name := "measures_core::net::<{closure@measures_core::balance_at::{closure#0}}>", id := (66170070745489327028539184871644163863 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const measures_core::Transfer>::cast::<()>» : RustFn := { name := "core::ptr::const_ptr::<impl *const measures_core::Transfer>::cast::<()>", id := (151324709176444677636862956955876975767 : Int) }
def Fn.«<core::ptr::non_null::NonNull<measures_core::Addr> as core::cmp::PartialEq>::eq» : RustFn := { name := "<core::ptr::non_null::NonNull<measures_core::Addr> as core::cmp::PartialEq>::eq", id := (151202314379397579081111640239073770647 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::entry_in_after::{closure#0}::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::entry_in_after::{closure#0}::{closure#0}}>", id := (73614406934850851533497971961643717271 : Int) }
def Fn.«<alloc::alloc::Global as core::alloc::Allocator>::deallocate» : RustFn := { name := "<alloc::alloc::Global as core::alloc::Allocator>::deallocate", id := (30100082492102357042919994070330458519 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_total_in::{closure#0}::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_total_in::{closure#0}::{closure#0}}> - shim(None)", id := (97920912748716843408977263563712832919 : Int) }
def Fn.«core::fmt::Arguments::<'_>::from_str» : RustFn := { name := "core::fmt::Arguments::<'_>::from_str", id := (72213781763269989042978836912174212503 : Int) }
def Fn.«core::slice::iter::Iter::<'_, i64>::new» : RustFn := { name := "core::slice::iter::Iter::<'_, i64>::new", id := (4619454033532200851674830665163974871 : Int) }
def Fn.«core::num::<impl usize>::overflowing_mul» : RustFn := { name := "core::num::<impl usize>::overflowing_mul", id := (4513410926880476261854511142368429271 : Int) }
def Fn.«measures_core::is_destroy» : RustFn := { name := "measures_core::is_destroy", id := (96324908456855936933343374242568562391 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[measures_core::Transfer]>::from_ref» : RustFn := { name := "core::ptr::non_null::NonNull::<[measures_core::Transfer]>::from_ref", id := (78236332345165222680083535352613973463 : Int) }
def Fn.«core::ptr::non_null::NonNull::<[u8]>::as_non_null_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<[u8]>::as_non_null_ptr", id := (160735959918076232296154561072049210679 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::intra_out::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::intra_out::{closure#0}}> - shim(None)", id := (66632334872833116146170591742692157239 : Int) }
def Fn.«<core::ptr::non_null::NonNull<measures_core::WalletInput<'_>> as core::cmp::PartialEq>::eq» : RustFn := { name := "<core::ptr::non_null::NonNull<measures_core::WalletInput<'_>> as core::cmp::PartialEq>::eq", id := (120272410694856910330982873750804893495 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::destroyed_up_to::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::destroyed_up_to::{closure#0}}> - shim(None)", id := (49123045961468201616592981452324865207 : Int) }
def Fn.«measures_core::round_half_even» : RustFn := { name := "measures_core::round_half_even", id := (32145971519760779432340592549821346999 : Int) }
def Fn.«core::num::<impl i32>::wrapping_abs» : RustFn := { name := "core::num::<impl i32>::wrapping_abs", id := (105154936353409774986021633381796990391 : Int) }
def Fn.«core::panicking::panic_const::panic_const_div_by_zero» : RustFn := { name := "core::panicking::panic_const::panic_const_div_by_zero", id := (27017548268605889629366853749707663479 : Int) }
def Fn.«<model of __rust_dealloc at unsafe fn(core::ptr::non_null::NonNull<u8>, usize, core::mem::alignment::Alignment)>» : RustFn := { name := "<model of __rust_dealloc at unsafe fn(core::ptr::non_null::NonNull<u8>, usize, core::mem::alignment::Alignment)>", id := (59844010267653206076754792119285234295 : Int) }
def Fn.«core::ptr::non_null::NonNull::<(measures_core::Addr, measures_core::Service)>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<(measures_core::Addr, measures_core::Service)>::as_ptr", id := (66291022359520669712011572125627257719 : Int) }
def Fn.«core::ptr::slice_from_raw_parts_mut::<u8>» : RustFn := { name := "core::ptr::slice_from_raw_parts_mut::<u8>", id := (90831598517497732791084300346940132215 : Int) }
def Fn.«measures_core::destroyed_before::{closure#0}» : RustFn := { name := "measures_core::destroyed_before::{closure#0}", id := (32591877174405353443993817436731534839 : Int) }
def Fn.«measures_core::entry_flow» : RustFn := { name := "measures_core::entry_flow", id := (34842060503401013391303131965082013199 : Int) }
def Fn.«core::slice::<impl [measures_core::WalletInput<'_>]>::len» : RustFn := { name := "core::slice::<impl [measures_core::WalletInput<'_>]>::len", id := (125269605604646626831847398397217401999 : Int) }
def Fn.«core::num::<impl u128>::checked_add» : RustFn := { name := "core::num::<impl u128>::checked_add", id := (23431016484111826894904242745685293455 : Int) }
def Fn.«<measures_core::Direction as core::cmp::PartialEq>::eq» : RustFn := { name := "<measures_core::Direction as core::cmp::PartialEq>::eq", id := (50653092125599849541119992615186820431 : Int) }
def Fn.«<core::ptr::non_null::NonNull<measures_core::Transfer> as core::cmp::PartialEq>::eq» : RustFn := { name := "<core::ptr::non_null::NonNull<measures_core::Transfer> as core::cmp::PartialEq>::eq", id := (12479993581165668866067075523628350287 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entry_in_after::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entry_in_after::{closure#0}}> - shim(None)", id := (35785534531354434416239944344215689679 : Int) }
def Fn.«core::option::Option::<usize>::ok_or::<alloc::collections::TryReserveErrorKind>» : RustFn := { name := "core::option::Option::<usize>::ok_or::<alloc::collections::TryReserveErrorKind>", id := (30131197228005294500285288532273327567 : Int) }
def Fn.«core::num::<impl u128>::checked_div» : RustFn := { name := "core::num::<impl u128>::checked_div", id := (23430517818652627007128633223913643055 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::entered::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::entered::{closure#0}}> - shim(None)", id := (1874926308281246990585964511991724847 : Int) }
def Fn.«core::ptr::non_null::NonNull::<i64>::as_ptr» : RustFn := { name := "core::ptr::non_null::NonNull::<i64>::as_ptr", id := (139271715244721389145694963509130764463 : Int) }
def Fn.«<core::slice::iter::Iter<'_, measures_core::Addr> as core::iter::traits::iterator::Iterator>::next» : RustFn := { name := "<core::slice::iter::Iter<'_, measures_core::Addr> as core::iter::traits::iterator::Iterator>::next", id := (20091026286103634885878370731685431727 : Int) }
def Fn.«core::ptr::metadata::metadata::<[u8]>» : RustFn := { name := "core::ptr::metadata::metadata::<[u8]>", id := (8586619058249235659138233691742537583 : Int) }
def Fn.«measures_harness::p3_destroyed_between::{closure#0}» : RustFn := { name := "measures_harness::p3_destroyed_between::{closure#0}", id := (96590053378758048272160984699404516079 : Int) }
def Fn.«measures_core::freeze_time» : RustFn := { name := "measures_core::freeze_time", id := (65847176710998258487633889502068726255 : Int) }
def Fn.«measures_core::flow_of::{closure#1}» : RustFn := { name := "measures_core::flow_of::{closure#1}", id := (99324067856842598001685805697650118127 : Int) }
def Fn.«measures_core::entry_flow::{closure#0}::{closure#0}» : RustFn := { name := "measures_core::entry_flow::{closure#0}::{closure#0}", id := (91227922035618524808290625931353863711 : Int) }
def Fn.«<model of __rust_alloc_error_handler at unsafe fn(usize, usize) -> !>» : RustFn := { name := "<model of __rust_alloc_error_handler at unsafe fn(usize, usize) -> !>", id := (84961949181266858200970067738227408159 : Int) }
def Fn.«core::option::Option::<measures_core::Addr>::is_some» : RustFn := { name := "core::option::Option::<measures_core::Addr>::is_some", id := (147066099044304106600633607580897886367 : Int) }
def Fn.«core::ptr::drop_in_place::<{closure@measures_core::destroyed_before::{closure#0}}> - shim(None)» : RustFn := { name := "core::ptr::drop_in_place::<{closure@measures_core::destroyed_before::{closure#0}}> - shim(None)", id := (23502738391048718095247833675995517535 : Int) }
def Fn.«measures_core::in_after_listing» : RustFn := { name := "measures_core::in_after_listing", id := (32405792026624238158576209295152676191 : Int) }
def Fn.«<alloc::collections::TryReserveError as core::convert::From<alloc::collections::TryReserveError>>::from» : RustFn := { name := "<alloc::collections::TryReserveError as core::convert::From<alloc::collections::TryReserveError>>::from", id := (1474555630742391990238084965358152543 : Int) }
def Fn.«measures_core::has_flow» : RustFn := { name := "measures_core::has_flow", id := (17640268595719395212008963599371267295 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::cash_out_amount::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::cash_out_amount::{closure#0}}>", id := (16471998028622536267112367395059283679 : Int) }
def Fn.«core::hint::assert_unchecked::precondition_check» : RustFn := { name := "core::hint::assert_unchecked::precondition_check", id := (121289073479229104472741147141090461247 : Int) }
def Fn.«measures_core::is_counted» : RustFn := { name := "measures_core::is_counted", id := (114345938951107742979467663306891454783 : Int) }
def Fn.«core::ptr::const_ptr::<impl *const ()>::is_aligned_to» : RustFn := { name := "core::ptr::const_ptr::<impl *const ()>::is_aligned_to", id := (56753743486897067513515912677522484415 : Int) }
def Fn.«core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[(measures_core::Addr, measures_core::Service)]>::into_iter» : RustFn := { name := "core::slice::iter::<impl core::iter::traits::collect::IntoIterator for &[(measures_core::Addr, measures_core::Service)]>::into_iter", id := (108803005036356833595905669254574771327 : Int) }
def Fn.«measures_core::total::<{closure@measures_core::entry_out_before::{closure#0}::{closure#0}}>» : RustFn := { name := "measures_core::total::<{closure@measures_core::entry_out_before::{closure#0}::{closure#0}}>", id := (67913233080417986559875289033825785215 : Int) }
def Fn.«core::mem::size_of::<i64>» : RustFn := { name := "core::mem::size_of::<i64>", id := (116504007301603807979704242220814874879 : Int) }
def Global.«const [24 bytes] 5da34650c5ed65e2» : RustGlobal := { name := "const [24 bytes] 5da34650c5ed65e2", id := (147261401079080483917391920130482435776 : Int) }
def Global.«"unsafe precondition(s) violated:"… [198 bytes] 1250ea94ac6124b2» : RustGlobal := { name := "\"unsafe precondition(s) violated:\"… [198 bytes] 1250ea94ac6124b2", id := (126413677017298377228180204987874020256 : Int) }
def Global.«"unsafe precondition(s) violated:"… [221 bytes] f74a79be368c082d» : RustGlobal := { name := "\"unsafe precondition(s) violated:\"… [221 bytes] f74a79be368c082d", id := (128311593049105541510035069145047455408 : Int) }
def Global.«const [24 bytes] 19ed006b3f8b89df» : RustGlobal := { name := "const [24 bytes] 19ed006b3f8b89df", id := (116993982248746213546700591315606938544 : Int) }
def Global.«const [24 bytes] ce14505845e26998» : RustGlobal := { name := "const [24 bytes] ce14505845e26998", id := (14854334869456937541052092456293043056 : Int) }
def Global.«const [24 bytes] a4145564aed397d2» : RustGlobal := { name := "const [24 bytes] a4145564aed397d2", id := (168470430383189003647733960791728929008 : Int) }
def Global.«const [72 bytes] 33f2bff3ff0fba04» : RustGlobal := { name := "const [72 bytes] 33f2bff3ff0fba04", id := (60328084088344802243790525942754659720 : Int) }
def Global.«const [24 bytes] 06fa1791b59ba83d» : RustGlobal := { name := "const [24 bytes] 06fa1791b59ba83d", id := (16728342186911119528377019593653457624 : Int) }
def Global.«"unsafe precondition(s) violated:"… [228 bytes] 52577965963a249b» : RustGlobal := { name := "\"unsafe precondition(s) violated:\"… [228 bytes] 52577965963a249b", id := (17679305801977521550848224129898900728 : Int) }
def Global.«const [76 bytes] 07a020f73af73423» : RustGlobal := { name := "const [76 bytes] 07a020f73af73423", id := (169343455128350059874460053700213409284 : Int) }
def Global.«const [24 bytes] f144b66aa5d2373d» : RustGlobal := { name := "const [24 bytes] f144b66aa5d2373d", id := (111077137082732640222861512845316555012 : Int) }
def Global.«const [24 bytes] fc0b06d7cfb5b348» : RustGlobal := { name := "const [24 bytes] fc0b06d7cfb5b348", id := (167009821140417941182741969432964203268 : Int) }
def Global.«const [1 bytes] 165f0ef0fda1e9c6» : RustGlobal := { name := "const [1 bytes] 165f0ef0fda1e9c6", id := (124920713518635762276628820120028803972 : Int) }
def Global.«const [24 bytes] ac6e5ca717e23cc6» : RustGlobal := { name := "const [24 bytes] ac6e5ca717e23cc6", id := (59599924367573858361937243177779550564 : Int) }
def Global.«const [24 bytes] 929a5bd2a1a33f11» : RustGlobal := { name := "const [24 bytes] 929a5bd2a1a33f11", id := (46399567773617142759615140929207495396 : Int) }
def Global.«const [24 bytes] 9a9322dac4a4fc1d» : RustGlobal := { name := "const [24 bytes] 9a9322dac4a4fc1d", id := (164887132155033304577711978691245568820 : Int) }
def Global.«const [24 bytes] 33d50d85278e5099» : RustGlobal := { name := "const [24 bytes] 33d50d85278e5099", id := (6529358531460210245594500636158038708 : Int) }
def Global.«"assertion failed: elem_layout.si"… [73 bytes] 2f7bdc498fa9ee62» : RustGlobal := { name := "\"assertion failed: elem_layout.si\"… [73 bytes] 2f7bdc498fa9ee62", id := (5138818076416257675858586132235639628 : Int) }
def Global.«"attempt to divide with overflow"» : RustGlobal := { name := "\"attempt to divide with overflow\"", id := (155269934302400838515549477405640401836 : Int) }
def Global.«const [1 bytes] 165f0cf0fda1e660» : RustGlobal := { name := "const [1 bytes] 165f0cf0fda1e660", id := (154447764893550801351642968956631804652 : Int) }
def Global.«const [30 bytes] a3bd0b20e3ce7436» : RustGlobal := { name := "const [30 bytes] a3bd0b20e3ce7436", id := (37764805629643646007497674830501138972 : Int) }
def Global.«const [24 bytes] 895c78331897ef7f» : RustGlobal := { name := "const [24 bytes] 895c78331897ef7f", id := (1893113211803087543215794749361953212 : Int) }
def Global.«const [24 bytes] ea2cdf1b625a0f41» : RustGlobal := { name := "const [24 bytes] ea2cdf1b625a0f41", id := (79491839106220850873868728075874817986 : Int) }
def Global.«const [24 bytes] 5178fc5c7c96d822» : RustGlobal := { name := "const [24 bytes] 5178fc5c7c96d822", id := (158520067859763364051992896741065855266 : Int) }
def Global.«const [24 bytes] 3b45c27d3833b35d» : RustGlobal := { name := "const [24 bytes] 3b45c27d3833b35d", id := (134549668021550034355577270642028150322 : Int) }
def Global.«"unsafe precondition(s) violated:"… [186 bytes] 90be15e999f265f6» : RustGlobal := { name := "\"unsafe precondition(s) violated:\"… [186 bytes] 90be15e999f265f6", id := (72862375740527744929742507410184946922 : Int) }
def Global.«const [81 bytes] a606a2c8e8b2f035» : RustGlobal := { name := "const [81 bytes] a606a2c8e8b2f035", id := (39895041979131202369982430107900027370 : Int) }
def Global.«"assertion failed: T::LAYOUT.size"… [59 bytes] 436efd12519d7ec5» : RustGlobal := { name := "\"assertion failed: T::LAYOUT.size\"… [59 bytes] 436efd12519d7ec5", id := (45344521217885790389391211441168758586 : Int) }
def Global.«const [24 bytes] 1f2be3781a9860fd» : RustGlobal := { name := "const [24 bytes] 1f2be3781a9860fd", id := (88017686893679085841813043640900608634 : Int) }
def Global.«const [78 bytes] 0906fc40dcc0ba56» : RustGlobal := { name := "const [78 bytes] 0906fc40dcc0ba56", id := (124103568538618145908998257616313787770 : Int) }
def Global.«const [24 bytes] 212e9e89ae8fd3af» : RustGlobal := { name := "const [24 bytes] 212e9e89ae8fd3af", id := (38084633704299734835033801642673403014 : Int) }
def Global.«"unsafe precondition(s) violated:"… [281 bytes] a90868b782d90199» : RustGlobal := { name := "\"unsafe precondition(s) violated:\"… [281 bytes] a90868b782d90199", id := (113804487897667946691439131422298357574 : Int) }
def Global.«const [83 bytes] 7ac7793ef147405e» : RustGlobal := { name := "const [83 bytes] 7ac7793ef147405e", id := (112659646221219671031307969008948628598 : Int) }
def Global.«const [24 bytes] 47e3f2aaac5ba231» : RustGlobal := { name := "const [24 bytes] 47e3f2aaac5ba231", id := (146057879270013097436457839210793048694 : Int) }
def Global.«const [80 bytes] 3234d7494dae9147» : RustGlobal := { name := "const [80 bytes] 3234d7494dae9147", id := (55494849122304552843405848257991028982 : Int) }
def Global.«const [82 bytes] 9efacae2142204cc» : RustGlobal := { name := "const [82 bytes] 9efacae2142204cc", id := (139535950078983344388467602761818025294 : Int) }
def Global.«const [24 bytes] 8890de418c0ef349» : RustGlobal := { name := "const [24 bytes] 8890de418c0ef349", id := (40739164064285527462847685129588933582 : Int) }
def Global.«const [24 bytes] c15856fd5de62434» : RustGlobal := { name := "const [24 bytes] c15856fd5de62434", id := (13427088689791620988142051297312380590 : Int) }
def Global.«"unsafe precondition(s) violated:"… [259 bytes] ea95f162905102db» : RustGlobal := { name := "\"unsafe precondition(s) violated:\"… [259 bytes] ea95f162905102db", id := (123272074376959581656653767655996932718 : Int) }
def Global.«const [24 bytes] 9171e315aaee340d» : RustGlobal := { name := "const [24 bytes] 9171e315aaee340d", id := (115127650211936038029473400472249778590 : Int) }
def Global.«const [1 bytes] 165f12f0fda1f092» : RustGlobal := { name := "const [1 bytes] 165f12f0fda1f092", id := (124776757471518398818331970356890270046 : Int) }
def Global.«"unsafe precondition(s) violated:"… [186 bytes] 364fec383160a376» : RustGlobal := { name := "\"unsafe precondition(s) violated:\"… [186 bytes] 364fec383160a376", id := (80742449544281895967005894373409764414 : Int) }
def Global.«const [24 bytes] ecd7d0ae6dcff99e» : RustGlobal := { name := "const [24 bytes] ecd7d0ae6dcff99e", id := (138471424871591909282663247115085395518 : Int) }
def Global.«"assertion failed: <i128>::MIN as"… [59 bytes] e141163890ea75de» : RustGlobal := { name := "\"assertion failed: <i128>::MIN as\"… [59 bytes] e141163890ea75de", id := (132177009653066019530720469187153784638 : Int) }
def Global.«"assertion failed: old_layout.ali"… [58 bytes] a9c51b4b8247f1f3» : RustGlobal := { name := "\"assertion failed: old_layout.ali\"… [58 bytes] a9c51b4b8247f1f3", id := (144236020870317825552503206257819088894 : Int) }
def Global.«const [79 bytes] b9a0f04ccf73527b» : RustGlobal := { name := "const [79 bytes] b9a0f04ccf73527b", id := (149927440795965182526603134594841428481 : Int) }
def Global.«const [24 bytes] 4391b6efd6041500» : RustGlobal := { name := "const [24 bytes] 4391b6efd6041500", id := (113936421862239315317901268314906999169 : Int) }
def Global.«"attempt to divide by zero"» : RustGlobal := { name := "\"attempt to divide by zero\"", id := (145992350574247969470987572605683691729 : Int) }
def Global.«const [24 bytes] 0b30b311fce07eb8» : RustGlobal := { name := "const [24 bytes] 0b30b311fce07eb8", id := (145961002301280835374163914923178358449 : Int) }
def Global.«const [24 bytes] f8f79e76ca38ee89» : RustGlobal := { name := "const [24 bytes] f8f79e76ca38ee89", id := (161914811682456512399041803885363285361 : Int) }
def Global.«const [24 bytes] 215a80181ca26038» : RustGlobal := { name := "const [24 bytes] 215a80181ca26038", id := (4930594515766669697607797345268768969 : Int) }
def Global.«"capacity overflow"» : RustGlobal := { name := "\"capacity overflow\"", id := (106388548950114199096056114376325958057 : Int) }
def Global.«const [24 bytes] 32472c6ced709eb6» : RustGlobal := { name := "const [24 bytes] 32472c6ced709eb6", id := (113574085838959002369626006332187694489 : Int) }
def Global.«"assertion failed: <i128>::MIN as"… [59 bytes] 447ef36a9366fe72» : RustGlobal := { name := "\"assertion failed: <i128>::MIN as\"… [59 bytes] 447ef36a9366fe72", id := (31292079992194376473352329772263457113 : Int) }
def Global.«const [81 bytes] 2bef01259da34c8d» : RustGlobal := { name := "const [81 bytes] 2bef01259da34c8d", id := (24891194745603630335816328479596543193 : Int) }
def Global.«"`new_layout.size()` must be grea"… [72 bytes] e305f3780468579b» : RustGlobal := { name := "\"`new_layout.size()` must be grea\"… [72 bytes] e305f3780468579b", id := (157220240071076584561675018135852487385 : Int) }
def Global.«const [78 bytes] 3dbf7ce7e59306fb» : RustGlobal := { name := "const [78 bytes] 3dbf7ce7e59306fb", id := (55550359309155930342445853390615669817 : Int) }
def Global.«"unsafe precondition(s) violated:"… [210 bytes] 84b8594722c59741» : RustGlobal := { name := "\"unsafe precondition(s) violated:\"… [210 bytes] 84b8594722c59741", id := (127620953744146887417337731658991357625 : Int) }
def Global.«"is_aligned_to: align is not a power-of-two"» : RustGlobal := { name := "\"is_aligned_to: align is not a power-of-two\"", id := (41989271725715998708818413479693625273 : Int) }
def Global.«const [24 bytes] f7146037a4417100» : RustGlobal := { name := "const [24 bytes] f7146037a4417100", id := (77957395546018729230705720389676111925 : Int) }
def Global.«const [1 bytes] 165f0ff0fda1eb79» : RustGlobal := { name := "const [1 bytes] 165f0ff0fda1eb79", id := (160575052459822122803792485305495746357 : Int) }
def Global.«"attempt to calculate the remainder with overflow"» : RustGlobal := { name := "\"attempt to calculate the remainder with overflow\"", id := (29168082547492165085581841202745939085 : Int) }
def Global.«const [24 bytes] 0be63c837a14988f» : RustGlobal := { name := "const [24 bytes] 0be63c837a14988f", id := (142515247066830467229957361276788205261 : Int) }
def Global.«const [24 bytes] 34100830cb0784cf» : RustGlobal := { name := "const [24 bytes] 34100830cb0784cf", id := (45486118901247919464200099405806465005 : Int) }
def Global.«const [16 bytes] a95d27007bf21d72» : RustGlobal := { name := "const [16 bytes] a95d27007bf21d72", id := (151895863984464436859485168488496054941 : Int) }
def Global.«const [1 bytes] 165f0df0fda1e813» : RustGlobal := { name := "const [1 bytes] 165f0df0fda1e813", id := (159586742621312870376362790643874124189 : Int) }
def Global.«"assertion failed: additional > 0"» : RustGlobal := { name := "\"assertion failed: additional > 0\"", id := (32953541275890475453986032485201911101 : Int) }
def Global.«const [82 bytes] c6e73e36ae59fa50» : RustGlobal := { name := "const [82 bytes] c6e73e36ae59fa50", id := (30792614069406228007488255769336420093 : Int) }
def Global.«const [24 bytes] 4fbb5198f683cb16» : RustGlobal := { name := "const [24 bytes] 4fbb5198f683cb16", id := (99842864137467696222991319713846134883 : Int) }
def Global.«const [24 bytes] bbc7dc43110a23ae» : RustGlobal := { name := "const [24 bytes] bbc7dc43110a23ae", id := (121190849517046031227011974281720490083 : Int) }
def Global.«const [24 bytes] 9be6e912866c5a22» : RustGlobal := { name := "const [24 bytes] 9be6e912866c5a22", id := (25560466218914891312735734146104724499 : Int) }
def Global.«const [24 bytes] 3efe433ff37b1fd2» : RustGlobal := { name := "const [24 bytes] 3efe433ff37b1fd2", id := (131735938153882485016832042859738085555 : Int) }
def Global.«const [24 bytes] 24a0adfc8172e25a» : RustGlobal := { name := "const [24 bytes] 24a0adfc8172e25a", id := (91407449542125451972986271158987128051 : Int) }
def Global.«"is_nonoverlapping: `size_of::<T>"… [61 bytes] 2e8ee3c987fa5a06» : RustGlobal := { name := "\"is_nonoverlapping: `size_of::<T>\"… [61 bytes] 2e8ee3c987fa5a06", id := (3108554132574913953834419643869294955 : Int) }
def Global.«const [24 bytes] f5fa19d93e1a5c21» : RustGlobal := { name := "const [24 bytes] f5fa19d93e1a5c21", id := (116132478280230440410478776141900414619 : Int) }
def Global.«const [77 bytes] 1d463627e35397ef» : RustGlobal := { name := "const [77 bytes] 1d463627e35397ef", id := (19253982475245285150508334856108330203 : Int) }
def Global.«const [24 bytes] af269e7076651a8f» : RustGlobal := { name := "const [24 bytes] af269e7076651a8f", id := (49774454585287870455045396767128682683 : Int) }
def Global.«const [24 bytes] 28a8dd92da3e989c» : RustGlobal := { name := "const [24 bytes] 28a8dd92da3e989c", id := (165076309943378954909818897541398490747 : Int) }
def Global.«const [24 bytes] 28071d1d6cd37e81» : RustGlobal := { name := "const [24 bytes] 28071d1d6cd37e81", id := (48977629391571972897973219030480301191 : Int) }
def Global.«const [32 bytes] 40b245474d61ecb8» : RustGlobal := { name := "const [32 bytes] 40b245474d61ecb8", id := (162031359757954886400525823296416577095 : Int) }
def Global.«"assertion failed: <u64>::MAX as "… [59 bytes] 45cb9d3afb50e61e» : RustGlobal := { name := "\"assertion failed: <u64>::MAX as \"… [59 bytes] 45cb9d3afb50e61e", id := (32005703109446576163456725069646789159 : Int) }
def Global.«const [24 bytes] 1e12ef4c2bf7457f» : RustGlobal := { name := "const [24 bytes] 1e12ef4c2bf7457f", id := (343747184202495052269209388891946791 : Int) }
def Global.«const [75 bytes] d76ee5233a0dd3c9» : RustGlobal := { name := "const [75 bytes] d76ee5233a0dd3c9", id := (107366272682021976946804882506952735655 : Int) }
def Global.«const [16 bytes] dc2baac7b96a33f2» : RustGlobal := { name := "const [16 bytes] dc2baac7b96a33f2", id := (38541067754591692154122952303288293591 : Int) }
def Global.«"assertion failed: <i64>::MAX as "… [59 bytes] 6e9991460aaea65a» : RustGlobal := { name := "\"assertion failed: <i64>::MAX as \"… [59 bytes] 6e9991460aaea65a", id := (14091941951402523201919177472994390839 : Int) }
def Global.«const [24 bytes] 6ff7df97a4ee992d» : RustGlobal := { name := "const [24 bytes] 6ff7df97a4ee992d", id := (146411819687790168850011998649440061303 : Int) }
def Global.«const [81 bytes] 8a194c352c8183c3» : RustGlobal := { name := "const [81 bytes] 8a194c352c8183c3", id := (149983289726439312929420027817537660175 : Int) }
def Global.«const [24 bytes] a4c18398245187fd» : RustGlobal := { name := "const [24 bytes] a4c18398245187fd", id := (152698241744938622402533051336172970287 : Int) }
def Global.«const [24 bytes] 8e9fe174253606c2» : RustGlobal := { name := "const [24 bytes] 8e9fe174253606c2", id := (112097530140709493267368124083698622495 : Int) }
def Global.«"attempt to calculate the remaind"… [57 bytes] acec8378e38fda9d» : RustGlobal := { name := "\"attempt to calculate the remaind\"… [57 bytes] acec8378e38fda9d", id := (130644135495112666346989507815558442143 : Int) }
def Global.«const [24 bytes] 1683b27d65c52c94» : RustGlobal := { name := "const [24 bytes] 1683b27d65c52c94", id := (115112893563023157684837541673799159007 : Int) }
def Global.«const [24 bytes] 77673cc931d672d6» : RustGlobal := { name := "const [24 bytes] 77673cc931d672d6", id := (52686275005995308749762103389000904255 : Int) }
def Global.«const [24 bytes] 47c424beb8fb13a0» : RustGlobal := { name := "const [24 bytes] 47c424beb8fb13a0", id := (10720929744371626014046295936426962111 : Int) }
def Global.«"unsafe precondition(s) violated:"… [283 bytes] 7d01b0754a26d1b8» : RustGlobal := { name := "\"unsafe precondition(s) violated:\"… [283 bytes] 7d01b0754a26d1b8", id := (69240349908958021650967287114739546751 : Int) }

end Mir
