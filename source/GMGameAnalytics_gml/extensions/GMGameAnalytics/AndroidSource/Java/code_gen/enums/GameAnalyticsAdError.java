// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum GameAnalyticsAdError
{
    Unknown((int)1),
    Offline((int)2),
    NoFill((int)3),
    InternalError((int)4),
    InvalidRequest((int)5),
    UnableToPrecache((int)6);

    private final int value;
    private GameAnalyticsAdError(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static GameAnalyticsAdError from(int v)
    {
        switch (v)
        {
            case 1:
                return GameAnalyticsAdError.Unknown;
            case 2:
                return GameAnalyticsAdError.Offline;
            case 3:
                return GameAnalyticsAdError.NoFill;
            case 4:
                return GameAnalyticsAdError.InternalError;
            case 5:
                return GameAnalyticsAdError.InvalidRequest;
            case 6:
                return GameAnalyticsAdError.UnableToPrecache;
            default:
                return null;
        }
    }
}