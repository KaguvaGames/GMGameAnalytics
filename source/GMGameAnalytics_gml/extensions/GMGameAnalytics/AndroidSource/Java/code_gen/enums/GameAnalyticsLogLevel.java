// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum GameAnalyticsLogLevel
{
    Error((int)0),
    Warning((int)1),
    Info((int)2),
    Debug((int)3),
    Verbose((int)4);

    private final int value;
    private GameAnalyticsLogLevel(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static GameAnalyticsLogLevel from(int v)
    {
        switch (v)
        {
            case 0:
                return GameAnalyticsLogLevel.Error;
            case 1:
                return GameAnalyticsLogLevel.Warning;
            case 2:
                return GameAnalyticsLogLevel.Info;
            case 3:
                return GameAnalyticsLogLevel.Debug;
            case 4:
                return GameAnalyticsLogLevel.Verbose;
            default:
                return null;
        }
    }
}