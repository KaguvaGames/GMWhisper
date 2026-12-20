// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMWhisperInternal_ios.h"
#import "native/GMWhisperInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMWhisperInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMWhisperInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__whisper_get_version
{
    return __EXT_NATIVE__whisper_get_version();
}
- (char*)__EXT_NATIVE__whisper_get_library_version
{
    return __EXT_NATIVE__whisper_get_library_version();
}
- (double)__EXT_NATIVE__whisper_get_support
{
    return __EXT_NATIVE__whisper_get_support();
}
- (char*)__EXT_NATIVE__whisper_get_support_reason
{
    return __EXT_NATIVE__whisper_get_support_reason();
}
- (char*)__EXT_NATIVE__whisper_last_error
{
    return __EXT_NATIVE__whisper_last_error();
}
- (double)__EXT_NATIVE__whisper_get_languages:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__whisper_get_languages(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__whisper_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__whisper_get_stats(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__whisper_shutdown
{
    return __EXT_NATIVE__whisper_shutdown();
}
- (double)__EXT_NATIVE__whisper_model_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__whisper_model_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__whisper_model_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__whisper_model_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__whisper_model_load_vad:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__whisper_model_load_vad(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__whisper_model_load_vad_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__whisper_model_load_vad_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__whisper_model_free:(double)model
{
    return __EXT_NATIVE__whisper_model_free(model);
}
- (double)__EXT_NATIVE__whisper_model_get_info:(double)model arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__whisper_model_get_info(model, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__whisper_model_is_ready:(double)model
{
    return __EXT_NATIVE__whisper_model_is_ready(model);
}
- (double)__EXT_NATIVE__whisper_transcribe_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__whisper_transcribe_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__whisper_transcribe_file:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__whisper_transcribe_file(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__whisper_job_on_progress:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__whisper_job_on_progress(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__whisper_job_cancel:(double)job
{
    return __EXT_NATIVE__whisper_job_cancel(job);
}
- (double)__EXT_NATIVE__whisper_job_is_active:(double)job
{
    return __EXT_NATIVE__whisper_job_is_active(job);
}
- (double)__EXT_NATIVE__whisper_live_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__whisper_live_start(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__whisper_live_feed:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__whisper_live_feed(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__whisper_live_flush:(double)listener
{
    return __EXT_NATIVE__whisper_live_flush(listener);
}
- (double)__EXT_NATIVE__whisper_live_finish:(double)listener
{
    return __EXT_NATIVE__whisper_live_finish(listener);
}
- (double)__EXT_NATIVE__whisper_live_stop:(double)listener
{
    return __EXT_NATIVE__whisper_live_stop(listener);
}
- (double)__EXT_NATIVE__whisper_live_is_active:(double)listener
{
    return __EXT_NATIVE__whisper_live_is_active(listener);
}
- (double)__EXT_NATIVE__whisper_match_phrase:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__whisper_match_phrase(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__GMWhisper_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMWhisper_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMWhisper_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMWhisper_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

