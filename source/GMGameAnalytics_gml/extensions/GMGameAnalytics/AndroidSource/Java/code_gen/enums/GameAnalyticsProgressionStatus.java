// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum GameAnalyticsProgressionStatus
{
    Start((int)1),
    Complete((int)2),
    Fail((int)3);

    private final int value;
    private GameAnalyticsProgressionStatus(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static GameAnalyticsProgressionStatus from(int v)
    {
        switch (v)
        {
            case 1:
                return GameAnalyticsProgressionStatus.Start;
            case 2:
                return GameAnalyticsProgressionStatus.Complete;
            case 3:
                return GameAnalyticsProgressionStatus.Fail;
            default:
                return null;
        }
    }
}