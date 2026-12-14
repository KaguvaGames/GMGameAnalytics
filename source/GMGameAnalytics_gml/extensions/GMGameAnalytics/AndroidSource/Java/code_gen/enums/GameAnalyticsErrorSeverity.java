// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum GameAnalyticsErrorSeverity
{
    Debug((int)1),
    Info((int)2),
    Warning((int)3),
    Error((int)4),
    Critical((int)5);

    private final int value;
    private GameAnalyticsErrorSeverity(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static GameAnalyticsErrorSeverity from(int v)
    {
        switch (v)
        {
            case 1:
                return GameAnalyticsErrorSeverity.Debug;
            case 2:
                return GameAnalyticsErrorSeverity.Info;
            case 3:
                return GameAnalyticsErrorSeverity.Warning;
            case 4:
                return GameAnalyticsErrorSeverity.Error;
            case 5:
                return GameAnalyticsErrorSeverity.Critical;
            default:
                return null;
        }
    }
}