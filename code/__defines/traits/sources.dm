// This file contains all of the trait sources, or all of the things that grant traits.
// Several things such as `type` or `REF(src)` may be used in the ADD_TRAIT() macro as the "source", but this file contains all of the defines for immutable static strings.

/// cannot be removed without admin intervention
#define ROUNDSTART_TRAIT "roundstart"
/// This trait comes from when a mob is currently typing.
#define CURRENTLY_TYPING_TRAIT "currently_typing"
/// Trait given by performing an action (proc, verb, etc. Something that the USER can control)
#define ACTION_TRAIT "action"
/// Trait that is given by unholy effects or corruption. Can be dispelled by a chaplain with a nullrod.
#define UNHOLY_TRAIT "unholy"
/// trait associated to a stat value or range of
#define STAT_TRAIT "stat"
/// trait associated with an aberration
#define ABERRATION_TRAIT "aberration"
/// obtained from mapping helper
#define MAPPING_HELPER_TRAIT "mapping-helper"
