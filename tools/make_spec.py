# Writes spec.gmidl from a short description, so that the long property lines stay right
import re
out=[]
def o(s=""): out.append(s)
def cls(name, about, fields):
    o(); o("// "+about.replace("\n","\n// ")); o("[global]"); o("class `[[%s]]` prototype Object"%name); o("{")
    for f in fields:
        t,n,*c=f
        if c: o("    // "+c[0].replace("\n","\n    // "))
        if t.endswith("]") or t[0].isupper() or t.endswith("?"):
            o("    [field, type_hint = `%s`]"%t); o("    property %s : gmval { get; set; }"%n)
        else: o("    [field] property %s : %s { get; set; }"%(n,t))
    o("}")
def fn(sig, about, hint=None):
    o(); o("// "+about.replace("\n","\n// ")); o("[global, bind = typed_gml%s]"%(", type_hint = `%s`"%hint if hint else "")); o("function "+sig+";")
def enum(name, about, items):
    o(); o("// "+about); o("[global, bind = typed_gml]"); o("enum %s : int32"%name); o("{")
    for i,(n,v,*c) in enumerate(items): o("    %s = %d%s%s"%(n,v,"," if i<len(items)-1 else "", "    // "+c[0] if c else ""))
    o("}")
def head(s): o(); o("// "+"-"*115); o("// "+s); o("// "+"-"*115)
o("[gml_api]"); o("module GMWhisper;"); o()
o("""// GMWhisper: turns speech into text inside the game, offline, with whisper.cpp (OpenAI's Whisper models).
//
// 1. Load a model (a ggml .bin file) with whisper_model_load. It loads on a thread of its own.
// 2. whisper_transcribe_buffer / whisper_transcribe_file turn a recording into text.
// 3. whisper_live_start + whisper_live_feed listen to a microphone and give the text while the player speaks.
// 4. With `phrases` in the options, both also say which of your voice commands it was, with a score.
//
// Everything that takes time runs outside the game's thread and answers through a callback. Models, jobs and live listeners are
// numbers > 0. Functions that create one return the number or a negative WhisperStatus; the others return a WhisperStatus
// (Ok = 0). whisper_last_error() says in words what went wrong. The script GMWhisper_Tools has helpers for microphones.""")
head("Enums")
enum("WhisperStatus","What a function or a callback answers",[("Ok",0),("InvalidHandle",-1,"not a model, job or listener, or it was freed"),("InvalidArgument",-2),("FileNotFound",-3),
 ("LoadFailed",-4,"damaged, cut short, or not a ggml Whisper model"),("OutOfMemory",-5),("NotSupported",-6,"this processor or platform can't do it"),("Cancelled",-7),("Failed",-8,"the model stopped with an error"),
 ("BadAudio",-9,"no sound, too long, or a format that isn't known"),("NoVoiceModel",-10,"WhisperVad.Silero without whisper_model_load_vad")])
enum("WhisperFormat","The numbers of a sound in a buffer",[("S16",0,"buffer_s16: what GameMaker and GMMicrophone record"),("F32",1,"buffer_f32, -1 to 1"),("U8",2,"buffer_u8, 128 is silence")])
enum("WhisperVad","How to tell speech from silence",[("None",0,"everything is speech"),("Energy",1,"louder than the background. Costs nothing, loud noise also counts"),("Silero",2,"a small neural network. Needs whisper_model_load_vad")])
enum("WhisperDevice","What runs the model",[("Processor",0),("Graphics",1,"Apple's Metal. Elsewhere, or without it: the processor, see fallback_reason")])
enum("WhisperEvent","What a live listener tells",[("SpeechStarted",1,"the player started to speak"),("Partial",2,"the text so far; it can still change"),("Final",3,"the player stopped: the finished text of this utterance"),
 ("Level",4,"loudness, about ten times a second. Only with report_level"),("Stopped",5,"the last event: after whisper_live_finish, whisper_live_stop or an error")])
enum("WhisperProgress","What a job tells while it works",[("Percent",1),("Segment",2,"a finished piece of text")])
head("Options. Every field may be left out")
cls("WhisperModelOptions","For loading a model",[("int32?","device","WhisperDevice. Default: Processor"),("int32?","threads","Processor cores to use. Default 0: half of them, 1 to 4"),
 ("bool?","exact_word_times","Finds word times by looking at what the model listened to: better, needs more memory. Default false")])
cls("WhisperOptions","For a transcription",[("string?","language","\"en\", \"es\"... or \"auto\" (default) to detect it. Say it when you know it: it is safer and faster"),
 ("bool?","translate","English text, whatever language is spoken. Multilingual models only"),
 ("bool?","detect_only","Only finds the language, no text"),
 ("bool?","words","Also the words with their times"),
 ("string?","prompt","Text that could have come before: names and spellings to expect, or a style. At most about 200 words count"),
 ("string[]?","phrases","Voice commands: the result says which one fits best. At most 200, of 100 letters"),
 ("int32?","vad","WhisperVad: leaves out the parts without speech. Default None for recordings, Energy for a listener"),
 ("real?","vad_threshold","0 to 1. Higher: surer that it is speech. Default 0.5"),
 ("bool?","fast","Sound shorter than 30 s: look only at its own length, several times faster and a little less exact. Default true"),
 ("int32?","beam","How many texts are followed at once: 1 (default) is fastest, 5 a little better"),
 ("real?","temperature","0 (default): always the same text. Higher: more variation"),
 ("bool?","retry","Tries again with more variation when the text looks wrong. Default true"),
 ("bool?","sounds","Keeps descriptions such as [music] or (laughs). Default false"),
 ("int32?","max_letters","Longest piece, in letters (for subtitles). Default 0: the model decides")])
cls("WhisperLiveOptions","For a live listener: how the sound comes, when to answer, and how to transcribe",[("int32?","sample_rate","8000 to 192000. Default 16000"),("int32?","channels","1 to 8. Default 1"),("int32?","format","WhisperFormat. Default S16"),
 ("int32?","silence_ms","So much silence ends an utterance. Default 600"),("int32?","min_speech_ms","Shorter sounds are not speech. Default 120"),
 ("real?","max_speech_seconds","A longer utterance is cut into parts. 2 to 29, default 20"),
 ("int32?","partial_ms","Time between two Partial events. 0: none. Default 800. A slow device makes fewer"),
 ("bool?","report_level","Level events, for a meter. Default false"),
 ("WhisperOptions?","transcribe","As for whisper_transcribe_buffer. vad is how the listener finds speech (Default Energy; None: until whisper_live_finish)")])
head("Answers")
cls("WhisperModelInfo","A model",[("int32","model"),("bool","ready"),("int32","status","WhisperStatus"),("string","error_message"),("string","model_type","\"tiny\", \"base\", \"small\", \"medium\", \"large\""),
 ("bool","multilingual","false: English only"),("string","precision","\"q5_1\", \"f16\"..."),("int32","vocabulary"),("real","memory_bytes","The weights in memory"),("int32","device","WhisperDevice: what really runs it"),("string","device_name"),
 ("string","fallback_reason","Why the graphics chip is not used although it was asked for"),("int32","threads"),("real","load_ms"),("bool","has_vad","A Silero model was loaded with whisper_model_load_vad")])
cls("WhisperWord","A word",[("string","text"),("real","start","Seconds from the beginning of the sound"),("real","finish"),("real","probability","0 to 1")])
cls("WhisperSegment","A piece of text: a sentence or a part of one",[("int32","index"),("string","text"),("real","start","Seconds from the beginning of the sound"),("real","finish"),("real","probability","0 to 1, the mean of its words"),("real","no_speech","0 to 1: how likely there was no speech at all"),
 ("WhisperWord[]","words","Empty without `words` in the options")])
cls("WhisperResult","The answer of a job",[("int32","job"),("int32","status","WhisperStatus"),("string","error_message"),("string","text","The whole text"),("string","language","The language that was used or detected"),("real","language_probability","0 to 1 when it was detected, else 0"),
 ("bool","speech","false: there was no speech, as far as the voice detection or the model can tell"),("WhisperSegment[]","segments"),
 ("int32","phrase","Index in `phrases` of the best voice command, or -1"),("string","phrase_text"),("real","phrase_score","0 to 1. Below about 0.5 the player probably said something else"),("real[]","phrase_scores","The score of every phrase"),
 ("real","audio_seconds"),("real","process_ms")])
cls("WhisperProgressInfo","What the callback of whisper_job_on_progress gets",[("int32","job"),("int32","kind","WhisperProgress"),("real","progress","0 to 1"),("WhisperSegment","segment","Filled when kind is Segment")])
cls("WhisperLiveInfo","What the callback of a live listener gets",[("int32","listener"),("int32","kind","WhisperEvent"),("int32","utterance","Counts up from 1 with every SpeechStarted"),("string","text","Partial, Final: the text"),
 ("real","level","Level: 0 to 1"),("real","speech_probability","Level: 0 to 1"),("real","start","When the utterance started, in seconds since whisper_live_start"),("real","delay_seconds","Sound that still waits: grows when the device is too slow"),
 ("WhisperResult","result","Final: everything about it. Stopped: status and error_message")])
cls("WhisperMatch","A phrase that looks like a text",[("int32","index","-1: no phrases"),("string","phrase"),("real","score","0 to 1")])
cls("WhisperLanguage","A language that Whisper knows",[("string","code","\"es\""),("string","name","\"spanish\"")])
cls("WhisperLanguages","All of them",[("WhisperLanguage[]","languages")])
cls("WhisperStats","How much is in use",[("int32","models"),("int32","jobs"),("int32","listeners")])
head("Library")
fn("whisper_get_version() : string","Version of GMWhisper")
fn("whisper_get_library_version() : string","Version of whisper.cpp")
fn("whisper_get_support() : int32","Ok, or NotSupported when this processor is too old (x86 without AVX2, 64-bit ARM phones without dotprod and fp16)")
fn("whisper_get_support_reason() : string","\"\", or in words why not")
fn("whisper_last_error() : string","What went wrong last, in words")
fn("whisper_get_languages() : gmval","The languages of the multilingual models","WhisperLanguages")
fn("whisper_get_stats() : gmval","How much is in use","WhisperStats")
fn("whisper_shutdown() : int32","Cancels everything and frees everything. GameMaker calls it when the game ends; after it, everything can be used again")
head("Models")
fn("whisper_model_load(path : string, [type_hint = `WhisperModelOptions?`] options : gmval, callback : func) : int32","Loads a model on another thread: an included file, or a full path. callback(info) gets a WhisperModelInfo when it is ready or failed.\nJobs and listeners can be started at once: they wait for the model")
fn("whisper_model_load_buffer([type_hint = buffer] model_data, offset : int32, size : int32, [type_hint = `WhisperModelOptions?`] options : gmval, callback : func) : int32","The same from a buffer, for a model that was downloaded or packed. The buffer can be deleted right after the call")
fn("whisper_model_load_vad(model : int32, path : string, callback : func) : int32","Loads a Silero voice detection model (0.9 MB) beside a model, for WhisperVad.Silero. callback(info) gets a WhisperModelInfo")
fn("whisper_model_load_vad_buffer(model : int32, [type_hint = buffer] vad_data, offset : int32, size : int32, callback : func) : int32","The same from a buffer")
fn("whisper_model_free(model : int32) : int32","Frees a model. Its jobs and listeners end: each gets its last callback, with Cancelled")
fn("whisper_model_get_info(model : int32) : gmval","","WhisperModelInfo")
out[-3]="// What is known about a model"
fn("whisper_model_is_ready(model : int32) : bool","true when the model is loaded")
head("Recordings")
fn("whisper_transcribe_buffer(model : int32, [type_hint = buffer] sound, offset : int32, size : int32, sample_rate : int32, channels : int32, format : int32, [type_hint = `WhisperOptions?`] options : gmval, callback : func) : int32",
 "Turns a sound in a buffer into text. The buffer can be changed or deleted right after the call. callback(result) gets a WhisperResult,\nexactly once. Jobs of one model run one after the other. Returns the job")
fn("whisper_transcribe_file(model : int32, path : string, [type_hint = `WhisperOptions?`] options : gmval, callback : func) : int32","The same for a .wav file: 8, 16, 24, 32 bit or float, any sample rate")
fn("whisper_job_on_progress(job : int32, callback : func) : int32","To follow a long job: callback(info) gets a WhisperProgressInfo for every few percent and every finished piece of text. Call it right\nafter starting the job")
fn("whisper_job_cancel(job : int32) : int32","Stops a job. Its callback comes with Cancelled")
fn("whisper_job_is_active(job : int32) : bool","true until the job's callback was sent")
head("Live listening")
fn("whisper_live_start(model : int32, [type_hint = `WhisperLiveOptions?`] options : gmval, callback : func) : int32","Starts a listener. callback(info) gets a WhisperLiveInfo for every event. Returns the listener")
fn("whisper_live_feed(listener : int32, [type_hint = buffer] sound, offset : int32, size : int32) : int32","Gives it the next piece of sound, of any length")
fn("whisper_live_flush(listener : int32) : int32","Ends the utterance now (the player let go of the talk button) and goes on listening. Without speech there is no Final event")
fn("whisper_live_finish(listener : int32) : int32","Ends the utterance, sends its Final event, then Stopped")
fn("whisper_live_stop(listener : int32) : int32","Stops at once, without a Final event. Stopped comes with Cancelled")
fn("whisper_live_is_active(listener : int32) : bool","true until Stopped was sent")
head("Text")
fn("whisper_match_phrase(text : string, [type_hint = `string[]`] phrases : gmval) : gmval","The phrase that looks most like a text, whatever its capitals, accents and punctuation. No model needed","WhisperMatch")
open("spec.gmidl","w",newline="\n",encoding="utf-8").write("\n".join(out)+"\n")
