"""Continuous pre-edge refresh request/ack checking against an approved FSM."""
from timing_semantics import initial_state, output_value, advance


def check_refresh(rule, records):
    observers = {o['channel']: o for o in rule['observers']}
    states, last, anchors, modes, previous = {}, {}, {}, {}, {}
    previous_actual = {}
    comparisons = unknown = 0
    evidence, intervals, observed_channels = [], [], set()
    coverage = dict(reset_to_due=0, rearm_to_due=0, acknowledgments=0,
                    held_without_ack=0, reset_samples=0)
    channel_coverage = {channel: dict(coverage) for channel in observers}
    def covered(channel, key):
        coverage[key] += 1
        channel_coverage[channel][key] += 1
    for event in records:
        if event.get('event') == 'reset':
            states.clear(); last.clear(); anchors.clear(); modes.clear(); previous.clear(); previous_actual.clear()
            continue
        if event.get('event') != 'refresh_state' or event.get('rule') != rule['rule']: continue
        channel = event.get('channel')
        if channel not in observers:
            unknown += 1; continue
        observer = observers[channel]
        model = observer['model']
        cycle, reset = event.get('cycle'), event.get('reset')
        request, ack = event.get('value'), event.get('ack')
        if type(cycle) is not int or reset not in (0, 1):
            unknown += 1; states.pop(channel, None); continue
        if reset == 0:
            states[channel] = initial_state(model)
            last[channel] = cycle
            anchors.pop(channel, None)
            modes[channel], previous[channel] = 'reset', 0
            previous_actual[channel] = 0
            covered(channel, 'reset_samples')
            continue
        # Pre-edge outputs may still be X at the first consuming reset edge.
        # They are not used during reset; require known values after release.
        if request not in (0,1) or ack not in (0,1):
            unknown += 1; states.pop(channel, None); continue
        if channel not in states or cycle != last[channel] + 1:
            unknown += 1; states.pop(channel, None); continue
        last[channel] = cycle
        if channel not in anchors: anchors[channel] = cycle
        expected = output_value(model, states[channel], 'ref_req')
        comparisons += 1
        observed_channels.add(channel)
        if request != expected:
            evidence.append(dict(event, result='FAIL', comparison='approved_refresh_request_state',
                expected=expected, observed=request, required_cycles=rule['required_cycles'],
                previous_cycle=anchors[channel], measured_cycles=cycle-anchors[channel]))
        actual_rise = request == 1 and not previous_actual.get(channel)
        if actual_rise:
            intervals.append(cycle - anchors[channel])
        if expected and not previous.get(channel):
            interval = cycle - anchors[channel]
            # A mismatch never supplies successful coverage evidence.
            # An early request still held at the due edge is not a boundary hit.
            if actual_rise:
                covered(channel, modes[channel] + '_to_due')
                evidence.append(dict(event, result='PASS', comparison=modes[channel]+'_to_due',
                    required_cycles=observer['expected_due_offset'], measured_cycles=interval,
                    previous_cycle=anchors[channel]))
        if expected and request == 1:
            if ack:
                covered(channel, 'acknowledgments')
                modes[channel] = 'rearm'
                anchors[channel] = cycle + 1
            else:
                covered(channel, 'held_without_ack')
        states[channel] = advance(model, states[channel], {'ref_ack': ack})
        previous[channel] = expected
        previous_actual[channel] = request
    violations = sum(e['result'] == 'FAIL' for e in evidence)
    missing = sorted(set(observers) - observed_channels)
    coverage_missing = ['channel {}: {}'.format(channel,key) for channel,values in channel_coverage.items()
                        for key in ('reset_to_due', 'rearm_to_due', 'acknowledgments', 'held_without_ack') if not values[key]]
    # Continuous samples before the due time are not proof that the due timer
    # fired. Both reset and re-arm intervals must be measured in this campaign.
    complete = comparisons and not unknown and not missing and all(values[k] for values in channel_coverage.values()
                for k in ('reset_to_due', 'rearm_to_due', 'acknowledgments'))
    return dict(rule, comparisons=comparisons, minimum_observed=min(intervals) if intervals else None,
                maximum_observed=max(intervals) if intervals else None,
                boundary_hits=sum(e['result']=='PASS' and e['measured_cycles']==e['required_cycles']
                                  for e in evidence),
                early_attempts=0, violations=violations, evidence=evidence,
                unknown_samples=unknown, missing_observer_channels=missing,
                refresh_coverage=coverage, refresh_channel_coverage=channel_coverage,
                refresh_coverage_missing=coverage_missing,
                result='FAIL' if violations else 'PASS' if complete else 'NOT_TESTED')
