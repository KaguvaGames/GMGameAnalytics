// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum GameAnalyticsResult
{
    Ok((int)0),
    NotInitialized((int)-1),
    AlreadyInitialized((int)-2),
    InvalidArgument((int)-3),
    Unsupported((int)-4),
    InternalError((int)-5);

    private final int value;
    private GameAnalyticsResult(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static GameAnalyticsResult from(int v)
    {
        switch (v)
        {
            case 0:
                return GameAnalyticsResult.Ok;
            case -1:
                return GameAnalyticsResult.NotInitialized;
            case -2:
                return GameAnalyticsResult.AlreadyInitialized;
            case -3:
                return GameAnalyticsResult.InvalidArgument;
            case -4:
                return GameAnalyticsResult.Unsupported;
            case -5:
                return GameAnalyticsResult.InternalError;
            default:
                return null;
        }
    }
}