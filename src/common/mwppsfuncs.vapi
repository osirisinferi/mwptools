[CCode (cheader_filename = "mwppsfuncs.h")]
namespace PSFunc {
#if !WINDOWS
	[CCode (cname="parse_wstatus")]
	int parse_wstatus(int stst, out int wsts);
#else
	[CCode (cname="create_win_process")]
	void *create_win_process(string cmd, int flags, out int ipipe, out int spipe, out int epipe, out uint32 pid);
	[CCode (cname="waitproc")]
	bool waitproc(void *h, out int sts);

	[CCode (cname="proc_kill")]
	void proc_kill (int32 pid);

	[CCode (cname="winsuspend")]
	void winsuspend (int32 pid);

	[CCode (cname="winresume")]
	void winresume (int32 pid);
#endif
	[CCode (cname="pid_from_name")]
	int[] pid_from_name(string name);
}
