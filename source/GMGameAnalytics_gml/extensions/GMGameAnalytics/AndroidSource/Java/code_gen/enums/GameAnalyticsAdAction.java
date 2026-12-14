// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum GameAnalyticsAdAction
{
    Clicked((int)1),
    Show((int)2),
    FailedShow((int)3),
    RewardReceived((int)4),
    Request((int)5),
    Loaded((int)6);

    private final int value;
    private GameAnalyticsAdAction(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static GameAnalyticsAdAction from(int v)
    {
        switch (v)
        {
            case 1:
                return GameAnalyticsAdAction.Clicked;
            case 2:
                return GameAnalyticsAdAction.Show;
            case 3:
                return GameAnalyticsAdAction.FailedShow;
            case 4:
                return GameAnalyticsAdAction.RewardReceived;
            case 5:
                return GameAnalyticsAdAction.Request;
            case 6:
                return GameAnalyticsAdAction.Loaded;
            default:
                return null;
        }
    }
}